from django.contrib import admin

from ..models import Sermon, SermonTranslation
from .mixins import LocalizedAdminMixin, TranslationInlineBase


class SermonTranslationInline(TranslationInlineBase):
    model = SermonTranslation
    fields = ('language', 'title', 'series_name', 'summary')


@admin.register(Sermon)
class SermonAdmin(LocalizedAdminMixin, admin.ModelAdmin):
    list_display = (
        'display_title',
        'speaker_name',
        'preached_on',
        'scripture_reference',
        'duration_minutes',
        'is_published',
        'display_languages',
    )
    list_filter = ('is_published', 'preached_on')
    search_fields = ('translations__title', 'speaker_name', 'scripture_reference')
    ordering = ('-preached_on',)
    readonly_fields = ('uuid', 'created_at', 'updated_at')
    inlines = (SermonTranslationInline,)
