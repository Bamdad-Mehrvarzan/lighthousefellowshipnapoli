from typing import Any

from django.contrib import admin
from django.db.models import QuerySet
from django.http import HttpRequest
from django.utils.translation import gettext_lazy as _

from ..constants import DEFAULT_LANGUAGE_CODE, SupportedLanguage


class TranslationInlineBase(admin.StackedInline):
    extra = 1
    max_num = len(SupportedLanguage)
    readonly_fields = ('created_at', 'updated_at')


class LocalizedAdminMixin:
    """
    نمایش عنوان اصلی (انگلیسی) و وضعیت زبان‌های ترجمه‌شده در لیست Django Admin
    بدون ایجاد کوئری اضافه (N+1).
    """

    def get_queryset(self, request: HttpRequest) -> QuerySet[Any]:
        return super().get_queryset(request).prefetch_related('translations')

    @admin.display(description=_('Title (EN)'))
    def display_title(self, obj: Any) -> str:
        translations = list(obj.translations.all())
        for item in translations:
            if item.language == DEFAULT_LANGUAGE_CODE:
                return getattr(item, 'title', getattr(item, 'tagline', str(obj)))
        if translations:
            first = translations[0]
            return getattr(first, 'title', getattr(first, 'tagline', str(obj)))
        return '—'

    @admin.display(description=_('Languages'))
    def display_languages(self, obj: Any) -> str:
        langs = sorted(t.language.upper() for t in obj.translations.all())
        return ', '.join(langs) if langs else '—'
