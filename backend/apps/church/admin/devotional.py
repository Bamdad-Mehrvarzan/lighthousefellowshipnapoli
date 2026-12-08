from django.contrib import admin

from ..models import DailyDevotional, DailyDevotionalTranslation
from .mixins import LocalizedAdminMixin, TranslationInlineBase


class DailyDevotionalTranslationInline(TranslationInlineBase):
    model = DailyDevotionalTranslation
    fields = ('language', 'title', 'excerpt', 'body', 'verse_text', 'prayer_prompt')


@admin.register(DailyDevotional)
class DailyDevotionalAdmin(LocalizedAdminMixin, admin.ModelAdmin):
    list_display = (
        'devotional_date',
        'display_title',
        'verse_reference',
        'is_published',
        'display_languages',
    )
    list_filter = ('is_published', 'devotional_date')
    search_fields = ('translations__title', 'verse_reference')
    ordering = ('-devotional_date',)
    readonly_fields = ('uuid', 'created_at', 'updated_at')
    inlines = (DailyDevotionalTranslationInline,)
