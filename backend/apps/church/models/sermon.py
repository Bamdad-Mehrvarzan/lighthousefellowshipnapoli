from django.db import models
from django.db.models.functions import Trim
from django.utils.translation import gettext_lazy as _

from core.models import BaseModel
from ..constants import SupportedLanguage


class Sermon(BaseModel):
    speaker_name = models.CharField(
        verbose_name=_('speaker'),
        max_length=150,
        default='Pastor Joe Benecasa',
    )
    preached_on = models.DateField(
        verbose_name=_('preached on'),
    )
    scripture_reference = models.CharField(
        verbose_name=_('scripture reference'),
        max_length=150,
        blank=True,
        help_text=_('e.g. "Hebrews 11:1-6" or "John 3:16".'),
    )
    duration_minutes = models.PositiveSmallIntegerField(
        verbose_name=_('duration (minutes)'),
        null=True,
        blank=True,
    )
    cover_image = models.ImageField(
        verbose_name=_('cover image'),
        upload_to='church/sermons/covers/',
        max_length=255,
        null=True,
        blank=True,
    )
    audio_file = models.FileField(
        verbose_name=_('audio file'),
        upload_to='church/sermons/audio/',
        max_length=255,
        null=True,
        blank=True,
        help_text=_('Optional MP3/M4A recording stored in media storage (S3).'),
    )
    video_url = models.URLField(
        verbose_name=_('external video URL'),
        blank=True,
        help_text=_('Optional YouTube or Vimeo link.'),
    )
    is_published = models.BooleanField(
        verbose_name=_('published'),
        default=True,
    )

    class Meta:
        verbose_name = _('sermon')
        verbose_name_plural = _('sermons')
        ordering = ('-preached_on', '-id')
        indexes = (
            models.Index(
                fields=('is_published', '-preached_on', '-id'),
                name='sermon_pub_date_idx',
            ),
        )

    def __str__(self) -> str:
        return f'{self.speaker_name} ({self.preached_on:%Y-%m-%d})'


class SermonTranslation(BaseModel):
    sermon = models.ForeignKey(
        verbose_name=_('sermon'),
        to=Sermon,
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
    series_name = models.CharField(
        verbose_name=_('series name'),
        max_length=150,
        blank=True,
    )
    summary = models.TextField(
        verbose_name=_('summary'),
        blank=True,
    )

    uuid = None

    class Meta:
        verbose_name = _('sermon translation')
        verbose_name_plural = _('sermon translations')
        constraints = (
            models.UniqueConstraint(
                fields=('sermon', 'language'),
                name='sermon_translation_lang_unique',
            ),
            models.CheckConstraint(
                condition=models.Q(title=Trim('title')) & ~models.Q(title=''),
                name='sermon_translation_title_non_empty',
            ),
        )

    def __str__(self) -> str:
        return f'{self.title} ({self.language})'
