from collections.abc import Collection

from google.auth.exceptions import GoogleAuthError, TransportError
from google.auth.transport import requests as google_requests
from google.oauth2 import id_token as google_id_token

# نگهداری یک نمونه در سطح پروسس برای استفاده مجدد از اتصالات TCP/TLS (Connection Pooling)
_google_request = google_requests.Request()

def verify_google_id_token(
    token: str,
    audience: str | Collection[str],
    clock_skew_in_seconds: int = 10,
) -> dict:
    allowed_audiences = {audience} if isinstance(audience, str) else set(audience)
    if not allowed_audiences:
        raise RuntimeError('GOOGLE_ALLOWED_CLIENT_IDS must not be empty.')

    try:
        payload = google_id_token.verify_oauth2_token(
            token,
            _google_request,
            audience=None,  # امضا، انقضا و issuer بررسی می‌شود؛ aud را پایین صریح چک می‌کنیم
            clock_skew_in_seconds=clock_skew_in_seconds,
        )
    except TransportError as exc:
        raise ConnectionError('Unable to reach Google authentication servers.') from exc
    except (ValueError, GoogleAuthError, KeyError) as exc:
        raise ValueError('Invalid or expired Google token.') from exc

    if payload.get('aud') not in allowed_audiences:
        raise ValueError('Invalid Google client ID.')

    sub = payload.get('sub')
    if not isinstance(sub, str) or not sub.strip():
        raise ValueError('Google token is missing subject.')

    if not payload.get('email') or payload.get('email_verified') is not True:
        raise PermissionError('Google account email is not verified.')

    return payload


from django.contrib.auth.models import update_last_login
from django.db import IntegrityError, transaction
from django.utils import timezone

from ...models import SocialAccount, User


def login_or_register_with_google(payload: dict) -> tuple[User, bool]:
    """
    ورود یا ثبت‌نام کاربر با پیلود تأییدشده گوگل.

    Returns:
        tuple[User, bool]: (user, is_new_user)

    Raises:
        PermissionError: در صورتی که حساب کاربری توسط ادمین غیرفعال شده باشد.
    """
    try:
        return _login_or_register_with_google_atomic(payload)
    except IntegrityError:
        # مدیریت درخواست‌های هم‌زمان (مثلاً دبل‌کلیک کاربر هنگام ثبت‌نام اول)
        return _login_or_register_with_google_atomic(payload)


class SocialAccountConflictError(Exception):
    """زمانی رخ می‌دهد که کاربر از قبل به یک اکانت دیگر از همین Provider متصل باشد."""


@transaction.atomic
def _login_or_register_with_google_atomic(payload: dict) -> tuple[User, bool]:
    google_sub = payload['sub'].strip()
    email = User.objects.normalize_email(payload['email']).strip().lower()
    first_name = (payload.get('given_name') or '').strip()[:150]
    last_name = (payload.get('family_name') or '').strip()[:150]

    # ۱. دفعات بعدی: پیدا کردن مستقیم کاربر از روی کلید ثابت (sub)
    social_account = (
        SocialAccount.objects
        .select_related('user')
        .filter(provider=SocialAccount.Provider.GOOGLE, provider_user_id=google_sub)
        .first()
    )
    if social_account:
        user = social_account.user
        if not user.is_active:
            raise PermissionError('User account is disabled.')
        update_last_login(None, user)
        return user, False

    # ۲. دفعه اول با گوگل، ولی ایمیل از قبل در جدول User وجود دارد
    is_new_user = False
    try:
        user: User = User.objects.select_for_update().get(email=email)
        if user.is_email_verified:
            if not user.is_active:
                raise PermissionError('User account is disabled.')

            existing_sub = (
                SocialAccount.objects
                .filter(user=user, provider=SocialAccount.Provider.GOOGLE)
                .values_list('provider_user_id', flat=True)
                .first()
            )
            if existing_sub is not None:
                if existing_sub == google_sub:
                    # درخواست هم‌زمان (دابل‌کلیک) بوده و ریکوئست اول همین الان آن را وصل کرده است
                    update_last_login(None, user)
                    return user, False
                raise SocialAccountConflictError(
                    'This user is already linked to a different Google account.'
                )
        else:
            # جلوگیری از حمله Pre-hijacking: پاک‌سازی پسورد و نام تأییدنشده قبلی
            user.email_verified_at = timezone.now()
            user.is_active = True
            user.first_name = first_name
            user.last_name = last_name
            user.set_unusable_password()
            user.save(
                update_fields=[
                    'email_verified_at',
                    'is_active',
                    'first_name',
                    'last_name',
                    'password',
                    'updated_at',
                ]
            )
    except User.DoesNotExist:
        # ۳. کاربر کاملاً جدید
        user = User(
            email=email,
            first_name=first_name,
            last_name=last_name,
            is_active=True,
            email_verified_at=timezone.now(),
            signup_method=User.SignupMethod.GOOGLE,
        )
        user.set_unusable_password()
        user.save()
        is_new_user = True

    SocialAccount.objects.create(
        user=user,
        provider=SocialAccount.Provider.GOOGLE,
        provider_user_id=google_sub,
    )
    update_last_login(None, user)
    return user, is_new_user