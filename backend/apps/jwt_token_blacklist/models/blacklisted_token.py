from django.db import models
from django.utils.translation import gettext_lazy as _

from .outstanding_token import OutstandingToken


class BlacklistedToken(models.Model):

    token = models.OneToOneField(
        verbose_name=_('token'),
        to=OutstandingToken,
        on_delete=models.CASCADE,
        primary_key=True,
        related_name='blacklisted_token',
        editable=False,
        # serializder false?
    )
    blacklisted_at = models.DateTimeField(
        verbose_name=_('blacklisted at'),
        auto_now_add=True,
    )

    class Meta:
        verbose_name = _('Blacklisted Token')
        verbose_name_plural = _('Blacklisted Tokens')

    def __str__(self) -> str:
        return _('Blacklisted token for %(user)s') % {
            'user': self.token.user or _('deleted user'),
        }
