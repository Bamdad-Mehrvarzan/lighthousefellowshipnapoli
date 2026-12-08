from django.db import models
from django.db.models.functions import Trim
from django.utils.translation import gettext_lazy as _

from core.models import BaseModel
from ..constants import SupportedLanguage


class CoreBelief(BaseModel):
    """
    اصول اعتقادی کلیسا (16 Fundamental Truths).
    """

    order = models.PositiveSmallIntegerField(
        verbose_name=_('display order'),
        help_text=_('Numbering from 1 to 16.'),
    )
    scripture_references = models.CharField(
        verbose_name=_('scripture references'),
        max_length=300,
        blank=True,
        help_text=_('e.g. "2 Timothy 3:15-17; 1 Thessalonians 2:13".'),
    )
    is_published = models.BooleanField(
        verbose_name=_('published'),
        default=True,
    )

    class Meta:
        verbose_name = _('core belief')
        verbose_name_plural = _('core beliefs')
        ordering = ('order', 'id')
        constraints = (
            models.UniqueConstraint(
                fields=('order',),
                name='core_belief_order_unique',
            ),
            models.CheckConstraint(
                condition=models.Q(order__gte=1),
                name='core_belief_order_positive_check',
            ),
        )
        indexes = (
            models.Index(
                fields=('is_published', 'order'),
                name='core_belief_pub_order_idx',
            ),
        )

    def __str__(self) -> str:
        return f'Core Belief #{self.order}'


class CoreBeliefTranslation(BaseModel):
    belief = models.ForeignKey(
        verbose_name=_('core belief'),
        to=CoreBelief,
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
    summary = models.TextField(
        verbose_name=_('summary'),
    )

    uuid = None

    class Meta:
        verbose_name = _('core belief translation')
        verbose_name_plural = _('core belief translations')
        constraints = (
            models.UniqueConstraint(
                fields=('belief', 'language'),
                name='core_belief_translation_lang_unique',
            ),
            models.CheckConstraint(
                condition=models.Q(title=Trim('title')) & ~models.Q(title=''),
                name='core_belief_translation_title_non_empty',
            ),
        )

    def __str__(self) -> str:
        return f'#{self.belief.order} - {self.title} ({self.language})'
