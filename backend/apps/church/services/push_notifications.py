from dataclasses import dataclass
import json
import logging
from pathlib import Path
import threading
from typing import Any

from django.conf import settings
from django.db import transaction
from django.utils import timezone
import firebase_admin
from firebase_admin import credentials, messaging

from ..constants import DEFAULT_LANGUAGE_CODE, SupportedLanguage
from ..models import PushAnnouncement

logger = logging.getLogger(__name__)

_firebase_lock = threading.Lock()


@dataclass(frozen=True, slots=True)
class FirebaseStatus:
    is_configured: bool
    reason: str


@dataclass(frozen=True, slots=True)
class DispatchResult:
    dispatched: bool
    status: str
    message: str
    report: dict[str, dict[str, str]]


def ensure_firebase_initialized() -> FirebaseStatus:
    """
    مقداردهی ایمن و Thread-Safe برای firebase-admin==7.8.0.
    در صورت نبود فایل یا JSON کلید، هیچ کرشی رخ نمی‌دهد و وضعیت غیرفعال برگردانده می‌شود.
    """
    if firebase_admin._apps:
        return FirebaseStatus(is_configured=True, reason='Firebase Admin SDK initialized.')

    with _firebase_lock:
        if firebase_admin._apps:
            return FirebaseStatus(is_configured=True, reason='Firebase Admin SDK initialized.')

        key_json_raw: str = getattr(settings, 'FIREBASE_SERVICE_ACCOUNT_KEY_JSON', '').strip()
        key_path_raw: str = getattr(settings, 'FIREBASE_SERVICE_ACCOUNT_KEY_PATH', '').strip()

        cred: credentials.Base | None = None

        if key_json_raw:
            try:
                cert_dict: dict[str, Any] = json.loads(key_json_raw)
                cred = credentials.Certificate(cert_dict)
            except (json.JSONDecodeError, ValueError) as exc:
                logger.warning('Invalid FIREBASE_SERVICE_ACCOUNT_KEY_JSON: %s', exc)
                return FirebaseStatus(
                    is_configured=False,
                    reason='Invalid Firebase service account JSON configuration.',
                )
        elif key_path_raw:
            key_path = Path(key_path_raw)
            if not key_path.is_file():
                logger.info('Firebase key file not found at %s; push notifications disabled.', key_path)
                return FirebaseStatus(
                    is_configured=False,
                    reason=f'Firebase credential file not found at {key_path}.',
                )
            try:
                cred = credentials.Certificate(str(key_path))
            except ValueError as exc:
                logger.warning('Failed to load Firebase credential file: %s', exc)
                return FirebaseStatus(
                    is_configured=False,
                    reason='Invalid Firebase credential file.',
                )
        else:
            return FirebaseStatus(
                is_configured=False,
                reason='Firebase credentials are not configured yet.',
            )

        firebase_admin.initialize_app(cred)
        logger.info('Firebase Admin SDK initialized successfully.')
        return FirebaseStatus(is_configured=True, reason='Firebase Admin SDK initialized.')


def build_topic_name(language_code: str) -> str:
    prefix: str = getattr(settings, 'FCM_ANNOUNCEMENTS_TOPIC_PREFIX', 'announcements').strip()
    return f'{prefix}_{language_code}'


def dispatch_push_announcement(announcement_id: int) -> DispatchResult:
    """
    ارسال ایمن و بدون Race Condition یک اطلاعیه چندزبانه به تاپیک‌های زبانی FCM.
    در حالت Retry پس از PARTIAL_FAILURE، زبان‌هایی که قبلاً با موفقیت ارسال شده‌اند
    دوباره ارسال نمی‌شوند.
    """
    firebase_status = ensure_firebase_initialized()
    if not firebase_status.is_configured:
        return DispatchResult(
            dispatched=False,
            status=PushAnnouncement.Status.DRAFT,
            message=f'Push skipped (Safe Mode): {firebase_status.reason}',
            report={},
        )

    # مرحله ۱: قفل کوتاه روی رکورد، خواندن گزارش قبلی و تغییر وضعیت اتمیک به SENDING
    with transaction.atomic():
        announcement = (
            PushAnnouncement.objects
            .select_for_update()
            .prefetch_related('translations')
            .filter(pk=announcement_id)
            .first()
        )
        if announcement is None:
            return DispatchResult(
                dispatched=False,
                status='not_found',
                message='Announcement not found.',
                report={},
            )

        if announcement.status not in (
            PushAnnouncement.Status.DRAFT,
            PushAnnouncement.Status.FAILED,
            PushAnnouncement.Status.PARTIAL_FAILURE,
        ):
            return DispatchResult(
                dispatched=False,
                status=announcement.status,
                message=f'Announcement cannot be sent in status "{announcement.status}".',
                report=announcement.delivery_report,
            )

        translations_by_lang = {
            t.language: (t.title, t.body)
            for t in announcement.translations.all()
        }
        if not translations_by_lang:
            return DispatchResult(
                dispatched=False,
                status=announcement.status,
                message='Cannot send an announcement without any translations.',
                report={},
            )

        fallback_pair = translations_by_lang.get(DEFAULT_LANGUAGE_CODE) or next(
            iter(translations_by_lang.values())
        )
        target_screen = announcement.target_screen
        target_resource_uuid = (
            str(announcement.target_resource_uuid)
            if announcement.target_resource_uuid
            else ''
        )
        announcement_uuid = str(announcement.uuid)
        previous_sent_at = announcement.sent_at
        existing_report: dict[str, Any] = (
            dict(announcement.delivery_report)
            if isinstance(announcement.delivery_report, dict)
            else {}
        )

        announcement.status = PushAnnouncement.Status.SENDING
        announcement.save(update_fields=['status', 'updated_at'])

    # مرحله ۲: ارسال شبکه‌ای به FCM خارج از تراکنش دیتابیس (با رد کردن زبان‌های قبلاً ارسال‌شده)
    report: dict[str, dict[str, str]] = {}
    already_sent_count = 0
    newly_sent_count = 0
    failed_count = 0

    for lang_code in SupportedLanguage.values:
        previous_entry = existing_report.get(lang_code)
        if isinstance(previous_entry, dict) and previous_entry.get('status') == 'sent':
            report[lang_code] = {
                str(k): str(v) for k, v in previous_entry.items()
            }
            already_sent_count += 1
            continue

        title, body = translations_by_lang.get(lang_code, fallback_pair)
        topic = build_topic_name(lang_code)

        fcm_message = messaging.Message(
            notification=messaging.Notification(
                title=title,
                body=body,
            ),
            data={
                'announcement_uuid': announcement_uuid,
                'target_screen': target_screen,
                'target_resource_uuid': target_resource_uuid,
                'language': lang_code,
            },
            topic=topic,
            android=messaging.AndroidConfig(
                priority='high',
                notification=messaging.AndroidNotification(
                    channel_id='lighthouse_announcements',
                ),
            ),
            apns=messaging.APNSConfig(
                payload=messaging.APNSPayload(
                    aps=messaging.Aps(
                        sound='default',
                    ),
                ),
            ),
        )

        try:
            message_id = messaging.send(fcm_message)
            report[lang_code] = {
                'topic': topic,
                'status': 'sent',
                'message_id': message_id,
            }
            newly_sent_count += 1
        except Exception as exc:
            logger.exception('FCM dispatch failed for announcement=%s lang=%s', announcement_id, lang_code)
            report[lang_code] = {
                'topic': topic,
                'status': 'failed',
                'error': str(exc)[:250],
            }
            failed_count += 1

    # مرحله ۳: محاسبه وضعیت نهایی و ذخیره گزارش در دیتابیس
    total_sent = already_sent_count + newly_sent_count
    if total_sent > 0 and failed_count == 0:
        final_status = PushAnnouncement.Status.SENT
    elif total_sent > 0 and failed_count > 0:
        final_status = PushAnnouncement.Status.PARTIAL_FAILURE
    else:
        final_status = PushAnnouncement.Status.FAILED

    updated_sent_at = timezone.now() if newly_sent_count > 0 else previous_sent_at

    with transaction.atomic():
        PushAnnouncement.objects.filter(pk=announcement_id).update(
            status=final_status,
            sent_at=updated_sent_at,
            delivery_report=report,
            updated_at=timezone.now(),
        )

    return DispatchResult(
        dispatched=newly_sent_count > 0,
        status=final_status,
        message=(
            f'Sent: {newly_sent_count}, '
            f'Skipped (already sent): {already_sent_count}, '
            f'Failed: {failed_count}.'
        ),
        report=report,
    )