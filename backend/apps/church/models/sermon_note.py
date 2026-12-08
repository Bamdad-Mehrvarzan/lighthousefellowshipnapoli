from django.core.exceptions import ValidationError
from django.db import models
from django.db.models.functions import Trim
from django.utils.translation import gettext_lazy as _

from core.models import BaseModel
from ..constants import SupportedLanguage
from ..services.sermon_notes_parser import validate_points_markup
from .sermon import Sermon


class SermonNoteTemplate(BaseModel):
    """
    قالب یادداشت‌های خطبه برای پر کردن جاهای خالی (Fill-in-the-Blank) حین مراسم.
    """

    sermon = models.OneToOneField(
        verbose_name=_('linked sermon'),
        to=Sermon,
        on_delete=models.SET_NULL,
        related_name='note_template',
        null=True,
        blank=True,
        help_text=_('Optional link to a recorded sermon.'),
    )
    speaker_name = models.CharField(
        verbose_name=_('speaker'),
        max_length=150,
        default='Pastor Joe Benecasa',
    )
    service_date = models.DateField(
        verbose_name=_('service date'),
    )
    scripture_reference = models.CharField(
        verbose_name=_('scripture reference'),
        max_length=150,
        blank=True,
        help_text=_('e.g. "Hebrews 11:1-6".'),
    )
    cover_image = models.ImageField(
        verbose_name=_('cover image'),
        upload_to='church/sermon_notes/',
        max_length=255,
        null=True,
        blank=True,
    )
    is_published = models.BooleanField(
        verbose_name=_('published'),
        default=True,
    )

    class Meta:
        verbose_name = _('sermon note template')
        verbose_name_plural = _('sermon note templates')
        ordering = ('-service_date', '-id')
        indexes = (
            models.Index(
                fields=('is_published', '-service_date', '-id'),
                name='sermon_note_pub_date_idx',
            ),
        )

    def __str__(self) -> str:
        return f'Notes: {self.speaker_name} ({self.service_date:%Y-%m-%d})'


class SermonNoteTemplateTranslation(BaseModel):
    template = models.ForeignKey(
        verbose_name=_('sermon note template'),
        to=SermonNoteTemplate,
        on_delete=models.CASCADE,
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
    subtitle = models.CharField(
        verbose_name=_('subtitle'),
        max_length=250,
        blank=True,
    )
    points_markup = models.TextField(
        verbose_name=_('fill-in-the-blank points'),
        help_text=_(
            'Enter one point per line. Wrap blank words in square brackets, e.g.:\n'
            'Faith is [trusting] when we cannot see.\n'
            'Faith requires [obedience] even in uncertainty.'
        ),
    )

    uuid = None

    class Meta:
        verbose_name = _('sermon note translation')
        verbose_name_plural = _('sermon note translations')
        constraints = (
            models.UniqueConstraint(
                fields=('template', 'language'),
                name='sermon_note_translation_lang_unique',
            ),
            models.CheckConstraint(
                condition=models.Q(title=Trim('title')) & ~models.Q(title=''),
                name='sermon_note_translation_title_non_empty',
            ),
        )

    def clean(self) -> None:
        super().clean()
        errors = validate_points_markup(self.points_markup)
        if errors:
            raise ValidationError({'points_markup': errors})

    def __str__(self) -> str:
        return f'{self.title} ({self.language})'
