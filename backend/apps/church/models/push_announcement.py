from django.db import models
from django.db.models.functions import Trim
from django.utils.translation import gettext_lazy as _

from core.models import BaseModel
from ..constants import SupportedLanguage


class PushAnnouncement(BaseModel):

    class Status(models.TextChoices):
        DRAFT = 'draft', _('Draft')
        SENDING = 'sending', _('Sending')
        SENT = 'sent', _('Sent')
        PARTIAL_FAILURE = 'partial_failure', _('Partial Failure')
        FAILED = 'failed', _('Failed')

    class TargetScreen(models.TextChoices):
        HOME = 'home', _('Home')
        EVENTS = 'events', _('Events')
        GROW = 'grow', _('Grow')
        NOTES = 'notes', _('Sermon Notes')
        MORE = 'more', _('More')

    status = models.CharField(
        verbose_name=_('delivery status'),
        max_length=20,
        choices=Status,
        default=Status.DRAFT,
        editable=False,
    )
    target_screen = models.CharField(
        verbose_name=_('target screen on tap'),
        max_length=20,
        choices=TargetScreen,
        default=TargetScreen.HOME,
        help_text=_('Screen to open when user taps the notification.'),
    )
    target_resource_uuid = models.UUIDField(
        verbose_name=_('target resource UUID'),
        null=True,
        blank=True,
        help_text=_('Optional UUID of an Event, Sermon, or Sermon Note for deep linking.'),
    )
    sent_at = models.DateTimeField(
        verbose_name=_('sent at'),
        null=True,
        blank=True,
        editable=False,
    )
    delivery_report = models.JSONField(
        verbose_name=_('delivery report'),
        default=dict,
        blank=True,
        editable=False,
    )

    class Meta:
        verbose_name = _('push announcement')
        verbose_name_plural = _('push announcements')
        ordering = ('-created_at', '-id')
        indexes = (
            models.Index(
                fields=('status', '-created_at'),
                name='push_ann_status_created_idx',
            ),
        )

    def __str__(self) -> str:
        return f'Announcement #{self.pk} [{self.get_status_display()}]'


class PushAnnouncementTranslation(BaseModel):
    announcement = models.ForeignKey(
        verbose_name=_('push announcement'),
        to=PushAnnouncement,
        on_delete=models.DB_CASCADE,
        related_name='translations',
        db_index=False,
    )
    language = models.CharField(
        verbose_name=_('language'),
        max_length=5,
        choices=SupportedLanguage,
    )
    title = models.CharField(
        verbose_name=_('notification title'),
        max_length=120,
    )
    body = models.CharField(
        verbose_name=_('notification body'),
        max_length=300,
    )

    uuid = None

    class Meta:
        verbose_name = _('push announcement translation')
        verbose_name_plural = _('push announcement translations')
        constraints = (
            models.UniqueConstraint(
                fields=('announcement', 'language'),
                name='push_ann_translation_lang_unique',
            ),
            models.CheckConstraint(
                condition=models.Q(title=Trim('title')) & ~models.Q(title=''),
                name='push_ann_translation_title_non_empty',
            ),
            models.CheckConstraint(
                condition=models.Q(body=Trim('body')) & ~models.Q(body=''),
                name='push_ann_translation_body_non_empty',
            ),
        )

    def __str__(self) -> str:
        return f'{self.title} ({self.language})'
