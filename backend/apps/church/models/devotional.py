from django.db import models
from django.db.models.functions import Trim
from django.utils.translation import gettext_lazy as _

from core.models import BaseModel
from ..constants import SupportedLanguage


class DailyDevotional(BaseModel):
    devotional_date = models.DateField(
        verbose_name=_('devotional date'),
    )
    verse_reference = models.CharField(
        verbose_name=_('verse reference'),
        max_length=150,
        help_text=_('e.g. "1 Peter 5:7".'),
    )
    cover_image = models.ImageField(
        verbose_name=_('cover image'),
        upload_to='church/devotionals/',
        max_length=255,
        null=True,
        blank=True,
    )
    is_published = models.BooleanField(
        verbose_name=_('published'),
        default=True,
    )

    class Meta:
        verbose_name = _('daily devotional')
        verbose_name_plural = _('daily devotionals')
        ordering = ('-devotional_date', '-id')
        constraints = (
            models.UniqueConstraint(
                fields=('devotional_date',),
                name='daily_devotional_date_unique',
                violation_error_code='unique_date',
                violation_error_message=_('A devotional already exists for this date.'),
            ),
        )
        indexes = (
            models.Index(
                fields=('is_published', '-devotional_date'),
                name='devotional_pub_date_idx',
            ),
        )

    def __str__(self) -> str:
        return f'{self.devotional_date:%Y-%m-%d} - {self.verse_reference}'


class DailyDevotionalTranslation(BaseModel):
    devotional = models.ForeignKey(
        verbose_name=_('daily devotional'),
        to=DailyDevotional,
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
    excerpt = models.CharField(
        verbose_name=_('short excerpt'),
        max_length=300,
        blank=True,
        help_text=_('Short preview shown on the Grow card.'),
    )
    body = models.TextField(
        verbose_name=_('full devotional text'),
    )
    verse_text = models.TextField(
        verbose_name=_('verse text'),
        help_text=_('Localized Bible verse text for this day.'),
    )
    prayer_prompt = models.TextField(
        verbose_name=_('prayer prompt'),
        blank=True,
    )

    uuid = None

    class Meta:
        verbose_name = _('daily devotional translation')
        verbose_name_plural = _('daily devotional translations')
        constraints = (
            models.UniqueConstraint(
                fields=('devotional', 'language'),
                name='devotional_translation_lang_unique',
            ),
            models.CheckConstraint(
                condition=models.Q(title=Trim('title')) & ~models.Q(title=''),
                name='devotional_translation_title_non_empty',
            ),
        )

    def __str__(self) -> str:
        return f'{self.title} ({self.language})'
