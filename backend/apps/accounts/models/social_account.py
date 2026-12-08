from django.db import models
from django.db.models.functions import Trim
from django.utils.translation import gettext_lazy as _

from core.models import BaseModel
from .user import User


class SocialAccount(BaseModel):
    """
    Links a User to an external OAuth/OIDC identity provider (e.g., Google, Apple).

    Acts as an authentication key mapped to a User via the provider's stable,
    immutable identifier (`provider_user_id`), keeping sign-in decoupled from
    the user's email address. A single User may link multiple providers, with
    at most one account per provider.
    """

    class Provider(models.TextChoices):
        GOOGLE = 'google', _('Google')
        APPLE = 'apple', _('Apple')

    user = models.ForeignKey(
        verbose_name=_('user'),
        to=User,
        on_delete=models.DB_CASCADE,
        related_name='social_accounts',
        # Covered by the leading column of `social_account_user_provider_unique`.
        db_index=False,
    )
    provider = models.CharField(
        verbose_name=_('provider'),
        help_text=_('The external authentication provider for this linked account.'),
        max_length=10,
        choices=Provider,
        editable=False,
    )
    provider_user_id = models.CharField(
        verbose_name=_('provider user ID'),
        help_text=_('The stable, unique user identifier issued by the provider (e.g., OIDC sub).'),
        max_length=255,
        editable=False,
    )

    uuid = None  # Defined in BaseModel; internal auth record, never exposed via public APIs.
    updated_at = None  # Defined in BaseModel; all fields are immutable after creation.

    class Meta:
        verbose_name = _('social account')
        verbose_name_plural = _('social accounts')
        constraints = (
            models.UniqueConstraint(
                fields=('provider', 'provider_user_id'),
                name='social_account_provider_uid_unique',
                violation_error_code='unique',
                violation_error_message=_('This social account is already linked to a user.'),
            ),
            models.UniqueConstraint(
                fields=('user', 'provider'),
                name='social_account_user_provider_unique',
                violation_error_code='unique_user_provider',
                violation_error_message=_('This user already has a linked account for this provider.'),
            ),
            models.CheckConstraint(
                condition=models.Q(provider_user_id=Trim('provider_user_id')) & ~models.Q(provider_user_id=''),
                name='social_account_provider_uid_non_empty_check',
                violation_error_code='provider_uid_non_empty',
                violation_error_message=_('Provider user ID must be trimmed and non-empty.'),
            ),
        )

    def __str__(self) -> str:
        return f'{self.user_id} ({self.provider})'
