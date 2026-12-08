from django.contrib import admin

from ..models import Event, EventTranslation
from .mixins import LocalizedAdminMixin, TranslationInlineBase


class EventTranslationInline(TranslationInlineBase):
    model = EventTranslation
    fields = ('language', 'title', 'short_description', 'description', 'recurrence_label')


@admin.register(Event)
class EventAdmin(LocalizedAdminMixin, admin.ModelAdmin):
    list_display = (
        'display_title',
        'category',
        'starts_at',
        'is_featured',
        'is_published',
        'display_languages',
    )
    list_filter = ('category', 'is_featured', 'is_published', 'is_recurring')
    search_fields = ('translations__title', 'location_name')
    ordering = ('-starts_at',)
    readonly_fields = ('uuid', 'created_at', 'updated_at')
    inlines = (EventTranslationInline,)
