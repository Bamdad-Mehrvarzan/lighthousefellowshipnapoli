from django.db import models
from django.db.models.functions import (
    Lower,
    Trim,
)
from django.utils import timezone
from django.contrib.auth.base_user import AbstractBaseUser
from django.contrib.auth.models import PermissionsMixin
from django.utils.translation import gettext_lazy as _

from core.models import BaseModel
from ..managers import UserManager


class User(AbstractBaseUser, PermissionsMixin, BaseModel):
    """
    A fully featured User model with admin-compliant permissions.

    Users within the Django authentication system are represented by this
    model.

    Email and password are required. Other fields are optional.
    """

    class SignupMethod(models.TextChoices):

        EMAIL = 'email', _('Email')
        GOOGLE = 'google', _('Google')
        APPLE = 'apple', _('Apple')

    email = models.EmailField(
        verbose_name=_('email address'),
        help_text=_(
            'Required. Enter a valid email address.'
        ),
    )
    first_name = models.CharField(
        verbose_name=_('first name'),
        max_length=150,
        blank=True,
    )
    last_name = models.CharField(
        verbose_name=_('last name'),
        max_length=150,
        blank=True,
    )
    is_staff = models.BooleanField(
        verbose_name=_('staff status'),
        help_text=_('Designates whether the user can log into this admin site.'),
        default=False,
    )
    is_active = models.BooleanField(
        verbose_name=_('active'),
        help_text=_(
            'Designates whether this user should be treated as active. '
            'Unselect this instead of deleting accounts.'
        ),
        default=False,
    )
    date_joined = models.DateTimeField(
        verbose_name=_('date joined'),
        default=timezone.now,
        editable=False,
    )
    email_verified_at = models.DateTimeField(
        verbose_name=_('email verified at'),
        help_text=_('Designates when the user verified their email address.'),
        blank=True,
        null=True,
        editable=False,
    )
    # Tracks how the account was originally created: via direct email
    # registration or auto-registered on first sign-in with an OAuth provider (Google/Apple).
    signup_method = models.CharField(
        verbose_name=_('sign-up method'),
        help_text=_('The authentication method used to create this account.'),
        max_length=20,
        choices=SignupMethod,
        default=SignupMethod.EMAIL,
        editable=False,
    )
    password_changed_at = models.DateTimeField(
        verbose_name=_('password changed at'),
        blank=True,
        null=True,
        editable=False,
    )

    created_at = None  # Defined in BaseModel; date_joined serves the same purpose, so it is not needed here.

    objects: UserManager = UserManager()

    EMAIL_FIELD = 'email'
    USERNAME_FIELD = 'email'
    REQUIRED_FIELDS = ()

    class Meta:
        verbose_name = _('user')
        verbose_name_plural = _('users')
        constraints = (
            # Use UniqueConstraint instead of `email = EmailField(unique=True)` to avoid
            # Django's PostgreSQL backend creating an extra `varchar_pattern_ops` (`_like`)
            # index. PostgreSQL automatically creates a standard unique B-tree index to
            # back this constraint, so no separate `db_index=True` is needed.
            models.UniqueConstraint(
                fields=('email',),
                name='user_email_unique',
                violation_error_code='unique',
                violation_error_message=_('A user with that email already exists.'),
            ),
            models.CheckConstraint(
                condition=models.Q(email=Lower(Trim('email'))) & ~models.Q(email=''),
                name='user_email_lowercase_and_non_empty_check',
                violation_error_code='email_lowercase_and_non_empty',
                violation_error_message=_(
                    'Email address must be lowercase, trimmed, and non-empty.'
                ),
            ),
            models.CheckConstraint(
                condition=models.Q(is_active=False) | models.Q(email_verified_at__isnull=False),
                name='user_active_requires_verified_email_check',
                violation_error_code='active_requires_verified_email',
                violation_error_message=_(
                    'Active users must have a verified email address.'
                ),
            ),
        )
        indexes = (

            models.Index(
                fields=('-date_joined', '-id'),
                name='user_date_joined_id_idx',
            ),
        )

    def get_full_name(self):
        """
        Return the first_name plus the last_name, with a space in between.
        """
        full_name = '%s %s' % (self.first_name, self.last_name)
        return full_name.strip()

    def get_short_name(self):
        """Return the short name for the user."""
        return self.first_name

    @classmethod
    def get_email_field_name(cls):
        return cls.EMAIL_FIELD

    @classmethod
    def normalize_username(cls, username):
        """
        Since USERNAME_FIELD is 'email', override normalize_username
        so that AbstractBaseUser.clean() (and any internal Django auth code
        calling normalize_username) applies email normalization instead of
        raw Unicode NFKC.
        """
        return cls.objects.normalize_email(username)

    @property
    def is_email_verified(self) -> bool:
        return self.email_verified_at is not None
