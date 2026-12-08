from django.utils.translation import get_language
from rest_framework.permissions import AllowAny
from rest_framework.request import Request
from rest_framework.views import APIView

from ...constants import resolve_supported_language
from ..exceptions import church_exception_handler


class ChurchBaseAPIView(APIView):
    """
    کلاس پایه تمام APIViewهای عمومی کلیسا:
    - بدون نیاز به JWT Authentication (مطابق سیاست عمومی بودن اپلیکیشن)
    - استفاده از فرمت خطای یکپارچه `church_exception_handler`
    - استخراج و نرمال‌سازی زبان فعال از URL Prefix (i18n_patterns)
    """

    authentication_classes = ()
    permission_classes = (AllowAny,)

    def get_exception_handler(self):
        return church_exception_handler

    def get_request_language(self) -> str:
        return resolve_supported_language(get_language())

    def get_serializer_context(self, request: Request, language: str) -> dict[str, object]:
        return {
            'request': request,
            'language': language,
        }
