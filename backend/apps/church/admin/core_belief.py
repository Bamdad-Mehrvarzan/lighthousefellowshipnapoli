from django.contrib import admin

from ..models import CoreBelief, CoreBeliefTranslation
from .mixins import LocalizedAdminMixin, TranslationInlineBase


class CoreBeliefTranslationInline(TranslationInlineBase):
    model = CoreBeliefTranslation
    fields = ('language', 'title', 'summary')


@admin.register(CoreBelief)
class CoreBeliefAdmin(LocalizedAdminMixin, admin.ModelAdmin):
    list_display = ('order', 'display_title', 'scripture_references', 'display_languages', 'is_published')
    list_filter = ('is_published',)
    ordering = ('order',)
    readonly_fields = ('uuid', 'created_at', 'updated_at')
    inlines = (CoreBeliefTranslationInline,)
