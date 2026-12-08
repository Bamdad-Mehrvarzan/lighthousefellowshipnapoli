from django.db import models
from django.utils.translation import gettext_lazy as _


class SupportedLanguage(models.TextChoices):
    ENGLISH = 'en', _('English')
    ITALIAN = 'it', _('Italian')
    FRENCH = 'fr', _('French')
    SPANISH = 'es', _('Spanish')


DEFAULT_LANGUAGE_CODE: str = SupportedLanguage.ENGLISH.value
SUPPORTED_LANGUAGE_CODES: frozenset[str] = frozenset(SupportedLanguage.values)


def resolve_supported_language(language_code: str | None) -> str:
    """
    کد زبان دریافتی از Django LocaleMiddleware (مثلاً 'en-us' یا 'it') را به یکی از
    زبان‌های پشتیبانی‌شده اپلیکیشن نرمال‌سازی می‌کند و در غیر این صورت 'en' برمی‌گرداند.
    """
    if not language_code:
        return DEFAULT_LANGUAGE_CODE

    normalized = language_code.strip().lower()
    if normalized in SUPPORTED_LANGUAGE_CODES:
        return normalized

    base_code = normalized.split('-', maxsplit=1)[0]
    if base_code in SUPPORTED_LANGUAGE_CODES:
        return base_code

    return DEFAULT_LANGUAGE_CODE
