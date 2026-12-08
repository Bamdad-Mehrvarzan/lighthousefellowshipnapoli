from django.db import models
from django.db.models.functions import Trim
from django.utils.translation import gettext_lazy as _

from core.models import BaseModel
from ..constants import SupportedLanguage


class Event(BaseModel):

    class Category(models.TextChoices):
        SERVICE = 'service', _('Services')
        STUDY = 'study', _('Studies')
        COMMUNITY = 'community', _('Community')

    category = models.CharField(
        verbose_name=_('category'),
        max_length=20,
        choices=Category,
        default=Category.COMMUNITY,
    )
    starts_at = models.DateTimeField(
        verbose_name=_('starts at'),
    )
    ends_at = models.DateTimeField(
        verbose_name=_('ends at'),
        null=True,
        blank=True,
    )
    location_name = models.CharField(
        verbose_name=_('location name'),
        max_length=200,
        default='Lighthouse Fellowship Napoli',
    )
    location_address = models.CharField(
        verbose_name=_('location address'),
        max_length=300,
        default='Via Santa Maria a Cubito, 532, 80145 Napoli NA, Italy',
        blank=True,
    )
    is_recurring = models.BooleanField(
        verbose_name=_('recurring event'),
        default=False,
    )
    cover_image = models.ImageField(
        verbose_name=_('cover image'),
        upload_to='church/events/',
        max_length=255,
        null=True,
        blank=True,
    )
    is_featured = models.BooleanField(
        verbose_name=_('featured on home'),
        default=False,
    )
    is_published = models.BooleanField(
        verbose_name=_('published'),
        default=True,
    )

    class Meta:
        verbose_name = _('event')
        verbose_name_plural = _('events')
        ordering = ('starts_at', 'id')
        constraints = (
            models.CheckConstraint(
                condition=models.Q(ends_at__isnull=True) | models.Q(ends_at__gt=models.F('starts_at')),
                name='event_ends_after_starts_check',
                violation_error_code='ends_before_starts',
                violation_error_message=_('Event end time must be after start time.'),
            ),
        )
        indexes = (
            models.Index(
                fields=('is_published', 'starts_at'),
                name='event_pub_starts_idx',
            ),
            models.Index(
                fields=('is_published', 'category', 'starts_at'),
                name='event_pub_cat_starts_idx',
            ),
            models.Index(
                fields=('is_published', 'is_featured', 'starts_at'),
                name='event_pub_feat_starts_idx',
            ),
        )

    def __str__(self) -> str:
        return f'{self.get_category_display()} @ {self.starts_at:%Y-%m-%d %H:%M}'


class EventTranslation(BaseModel):
    event = models.ForeignKey(
        verbose_name=_('event'),
        to=Event,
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
        verbose_name=_('title'),
        max_length=200,
    )
    short_description = models.CharField(
        verbose_name=_('short description'),
        max_length=300,
        blank=True,
    )
    description = models.TextField(
        verbose_name=_('full description'),
        blank=True,
    )
    recurrence_label = models.CharField(
        verbose_name=_('recurrence label'),
        max_length=100,
        blank=True,
        help_text=_('Optional localized label, e.g. "Every Sunday • 10:30 AM".'),
    )

    uuid = None

    class Meta:
        verbose_name = _('event translation')
        verbose_name_plural = _('event translations')
        constraints = (
            models.UniqueConstraint(
                fields=('event', 'language'),
                name='event_translation_lang_unique',
            ),
            models.CheckConstraint(
                condition=models.Q(title=Trim('title')) & ~models.Q(title=''),
                name='event_translation_title_non_empty',
            ),
        )

    def __str__(self) -> str:
        return f'{self.title} ({self.language})'
