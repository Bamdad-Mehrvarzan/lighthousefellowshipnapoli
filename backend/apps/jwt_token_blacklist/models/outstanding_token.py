from django.conf import settings
from django.db import models
from django.utils import timezone
from django.utils.translation import gettext_lazy as _


class OutstandingToken(models.Model):
    user = models.ForeignKey(
        verbose_name=_('user'),
        to=settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name='outstanding_tokens',  # یا '+' اگر رابطه‌ی معکوس نمی‌خواهید
        db_index=False,  # پوشش‌داده‌شده توسط ایندکس ترکیبی (user, expires_at)
        editable=False,
    )
    jti = models.CharField(
        verbose_name='JTI',
        max_length=255,
        editable=False,
    )
    token = models.TextField(
        verbose_name=_('token'),
        editable=False,
    )
    created_at = models.DateTimeField(
        verbose_name=_('created at'),
        default=timezone.now,
        editable=False,
    )
    expires_at = models.DateTimeField(
        verbose_name=_('expires at'),
        editable=False,
    )

    class Meta:
        verbose_name = _('Outstanding Token')
        verbose_name_plural = _('Outstanding Tokens')
        constraints = (
            models.UniqueConstraint(
                fields=('jti',),
                name='outstandingtoken_jti_unique',
                violation_error_code='unique',
                violation_error_message=_(
                    'An outstanding token with that JTI already exists.'
                ),
            ),
            models.CheckConstraint(
                condition=~models.Q(jti='') & ~models.Q(token=''),
                name='outstandingtoken_jti_and_token_non_empty_check',
                violation_error_code='jti_and_token_non_empty',
                violation_error_message=_('JTI and token must be non-empty.'),
            ),
            models.CheckConstraint(
                condition=models.Q(expires_at__gt=models.F('created_at')),
                name='outstandingtoken_expires_after_created_check',
                violation_error_code='expires_after_created',
                violation_error_message=_(
                    'Expiration time must be after creation time.'
                ),
            ),
        )
        indexes = (
            models.Index(
                fields=('expires_at',),
                name='ot_expires_at_idx',
            ),
            models.Index(
                fields=('user', 'expires_at'),
                name='ot_user_expires_at_idx',
            ),
        )

    def __str__(self) -> str:
        return _('Token for %(user)s (%(jti)s)') % {
            'user': self.user or _('deleted user'),
            'jti': self.jti,
        }
