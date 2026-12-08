from django.db import models
from django.db.models.functions import Trim
from django.utils.translation import gettext_lazy as _

from core.models import BaseModel
from ..constants import SupportedLanguage


class ChurchInfo(BaseModel):
    """
    اطلاعات مرکزی کلیسا (Singleton).
    فیلدهای غیرمتنی (آدرس، مختصات، تماس، لینک‌ها) در این مدل و
    متون چندزبانه در ChurchInfoTranslation ذخیره می‌شوند.
    """

    singleton_key = models.PositiveSmallIntegerField(
        default=1,
        editable=False,
    )
    church_name = models.CharField(
        verbose_name=_('church name'),
        max_length=150,
        default='Lighthouse Fellowship Napoli',
    )
    pastors_name = models.CharField(
        verbose_name=_('pastors name'),
        max_length=150,
        default='Pastors Joe & Mary Benecasa',
    )
    address = models.CharField(
        verbose_name=_('physical address'),
        max_length=300,
        default='Via Santa Maria a Cubito, 532, 80145 Napoli NA, Italy',
    )
    latitude = models.DecimalField(
        verbose_name=_('latitude'),
        max_digits=9,
        decimal_places=6,
        default=40.892400,
    )
    longitude = models.DecimalField(
        verbose_name=_('longitude'),
        max_digits=9,
        decimal_places=6,
        default=14.217900,
    )
    phone_number = models.CharField(
        verbose_name=_('phone number'),
        max_length=40,
        blank=True,
    )
    whatsapp_number = models.CharField(
        verbose_name=_('WhatsApp number'),
        max_length=40,
        blank=True,
        help_text=_('International format without spaces, e.g. +390811234567.'),
    )
    email = models.EmailField(
        verbose_name=_('contact email'),
        blank=True,
    )
    website_url = models.URLField(
        verbose_name=_('website URL'),
        default='https://www.lighthousefellowshipnapoli.org/',
        blank=True,
    )
    facebook_url = models.URLField(
        verbose_name=_('Facebook URL'),
        blank=True,
    )
    instagram_url = models.URLField(
        verbose_name=_('Instagram URL'),
        blank=True,
    )
    youtube_url = models.URLField(
        verbose_name=_('YouTube URL'),
        blank=True,
    )
    giving_url = models.URLField(
        verbose_name=_('giving / support link'),
        blank=True,
        help_text=_('External link or contact URL for donations/support.'),
    )
    sunday_worship_time = models.CharField(
        verbose_name=_('Sunday worship time'),
        max_length=50,
        default='10:30 AM',
    )
    wednesday_bible_study_time = models.CharField(
        verbose_name=_('Wednesday Bible study time'),
        max_length=50,
        default='6:30 PM',
    )

    class Meta:
        verbose_name = _('church information')
        verbose_name_plural = _('church information')
        constraints = (
            models.UniqueConstraint(
                fields=('singleton_key',),
                name='church_info_singleton_unique',
                violation_error_code='unique_singleton',
                violation_error_message=_('Only one Church Information record can exist.'),
            ),
            models.CheckConstraint(
                condition=models.Q(singleton_key=1),
                name='church_info_singleton_key_one_check',
                violation_error_code='invalid_singleton_key',
                violation_error_message=_('Singleton key must always be 1.'),
            ),
        )

    def __str__(self) -> str:
        return self.church_name


class ChurchInfoTranslation(BaseModel):
    church_info = models.ForeignKey(
        verbose_name=_('church information'),
        to=ChurchInfo,
        on_delete=models.DB_CASCADE,
        related_name='translations',
        db_index=False,
    )
    language = models.CharField(
        verbose_name=_('language'),
        max_length=5,
        choices=SupportedLanguage,
    )
    tagline = models.CharField(
        verbose_name=_('tagline'),
        max_length=160,
        help_text=_('Short welcoming motto shown on Home screen, e.g. "A place to belong".'),
    )
    subtitle = models.CharField(
        verbose_name=_('subtitle'),
        max_length=200,
        blank=True,
        help_text=_('e.g. "Faith • Community • Hope".'),
    )
    about_summary = models.TextField(
        verbose_name=_('about us summary'),
    )
    mission_statement = models.TextField(
        verbose_name=_('mission statement'),
        blank=True,
    )
    pastors_bio = models.TextField(
        verbose_name=_('pastors bio'),
        blank=True,
    )
    directions_note = models.TextField(
        verbose_name=_('directions & transit note'),
        blank=True,
        help_text=_('Helpful transit instructions, e.g. Metro Line 1 Chiaiano station.'),
    )
    esl_course_info = models.TextField(
        verbose_name=_('ESL course information'),
        blank=True,
    )
    giving_info = models.TextField(
        verbose_name=_('giving & support information'),
        blank=True,
    )

    uuid = None

    class Meta:
        verbose_name = _('church information translation')
        verbose_name_plural = _('church information translations')
        constraints = (
            models.UniqueConstraint(
                fields=('church_info', 'language'),
                name='church_info_translation_lang_unique',
            ),
            models.CheckConstraint(
                condition=models.Q(tagline=Trim('tagline')) & ~models.Q(tagline=''),
                name='church_info_translation_tagline_non_empty',
            ),
        )

    def __str__(self) -> str:
        return f'{self.church_info.church_name} ({self.language})'