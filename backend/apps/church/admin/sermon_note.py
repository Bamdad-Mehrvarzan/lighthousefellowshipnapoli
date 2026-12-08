from django.contrib import admin

from ..models import SermonNoteTemplate, SermonNoteTemplateTranslation
from .mixins import LocalizedAdminMixin, TranslationInlineBase


class SermonNoteTemplateTranslationInline(TranslationInlineBase):
    model = SermonNoteTemplateTranslation
    fields = ('language', 'title', 'subtitle', 'points_markup')


@admin.register(SermonNoteTemplate)
class SermonNoteTemplateAdmin(LocalizedAdminMixin, admin.ModelAdmin):
    list_display = (
        'display_title',
        'speaker_name',
        'service_date',
        'scripture_reference',
        'is_published',
        'display_languages',
    )
    list_filter = ('is_published', 'service_date')
    search_fields = ('translations__title', 'speaker_name', 'scripture_reference')
    autocomplete_fields = ('sermon',)
    ordering = ('-service_date',)
    readonly_fields = ('uuid', 'created_at', 'updated_at')
    inlines = (SermonNoteTemplateTranslationInline,)
