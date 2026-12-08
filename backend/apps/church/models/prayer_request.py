from django.db import models
from django.db.models.functions import Trim
from django.utils.translation import gettext_lazy as _

from core.models import BaseModel
from ..constants import SupportedLanguage


class PrayerRequest(BaseModel):

    class Status(models.TextChoices):
        NEW = 'new', _('New')
        PRAYED = 'prayed', _('Prayed For')
        ARCHIVED = 'archived', _('Archived')

    requester_name = models.CharField(
        verbose_name=_('requester name'),
        max_length=120,
        blank=True,
        help_text=_('Optional. Leave blank for anonymous requests.'),
    )
    requester_email = models.EmailField(
        verbose_name=_('requester email'),
        blank=True,
    )
    request_text = models.TextField(
        verbose_name=_('prayer request'),
    )
    is_confidential = models.BooleanField(
        verbose_name=_('pastoral team only (confidential)'),
        default=True,
    )
    submitted_language = models.CharField(
        verbose_name=_('submitted language'),
        max_length=5,
        choices=SupportedLanguage,
        default=SupportedLanguage.ENGLISH,
        editable=False,
    )
    status = models.CharField(
        verbose_name=_('status'),
        max_length=15,
        choices=Status,
        default=Status.NEW,
    )

    class Meta:
        verbose_name = _('prayer request')
        verbose_name_plural = _('prayer requests')
        ordering = ('-created_at', '-id')
        constraints = (
            models.CheckConstraint(
                condition=models.Q(request_text=Trim('request_text')) & ~models.Q(request_text=''),
                name='prayer_request_text_non_empty_check',
                violation_error_code='empty_request_text',
                violation_error_message=_('Prayer request text cannot be empty.'),
            ),
        )
        indexes = (
            models.Index(
                fields=('status', '-created_at'),
                name='prayer_req_status_created_idx',
            ),
        )

    def __str__(self) -> str:
        author = self.requester_name or _('Anonymous')
        return f'{author} ({self.created_at:%Y-%m-%d})'
