from collections.abc import Iterable
from typing import Any, TypeVar

from django.db import models
from django.db.models import Prefetch

from ..constants import DEFAULT_LANGUAGE_CODE

TTranslation = TypeVar('TTranslation', bound=models.Model)


def target_languages_for(language_code: str) -> tuple[str, ...]:
    if language_code == DEFAULT_LANGUAGE_CODE:
        return (DEFAULT_LANGUAGE_CODE,)
    return (language_code, DEFAULT_LANGUAGE_CODE)


def build_translation_prefetch(
    translation_model: type[TTranslation],
    language_code: str,
    *,
    only_fields: tuple[str, ...],
) -> Prefetch:
    """
    فقط ترجمه زبان درخواستی و زبان Fallback (انگلیسی) را در یک کوئری Prefetch می‌کند
    و نتیجه را در ویژگی حافظه‌ای `prefetched_translations` ذخیره می‌نماید.
    """
    queryset = (
        translation_model.objects
        .filter(language__in=target_languages_for(language_code))
        .only(*only_fields)
    )
    return Prefetch(
        'translations',
        queryset=queryset,
        to_attr='prefetched_translations',
    )


def pick_translation(obj: Any, language_code: str) -> Any | None:
    """
    انتخاب ترجمه زبان درخواستی با Fallback خودکار به انگلیسی بدون اجرای کوئری جدید.
    """
    translations: Iterable[Any] = getattr(obj, 'prefetched_translations', None) or ()
    fallback: Any | None = None

    for item in translations:
        if item.language == language_code:
            return item
        if item.language == DEFAULT_LANGUAGE_CODE:
            fallback = item

    if fallback is not None:
        return fallback

    for item in translations:
        return item
    return None
