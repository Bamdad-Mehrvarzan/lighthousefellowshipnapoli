from typing import Any

from django.db.models.fields.files import FieldFile
from rest_framework.request import Request


def build_media_url(file_field: FieldFile | None, request: Request | None) -> str | None:
    """
    ساخت آدرس کامل HTTPS برای فایل‌های S3 یا فایل‌های محلی.
    اگر فایلی آپلود نشده باشد None برمی‌گرداند.
    """
    if not file_field or not file_field.name:
        return None
    url: str = file_field.url
    if url.startswith(('http://', 'https://')):
        return url
    if request is not None:
        return request.build_absolute_uri(url)
    return url


def translated_attr(translation: Any | None, attr: str, default: str = '') -> str:
    if translation is None:
        return default
    value = getattr(translation, attr, default)
    return value if value is not None else default
