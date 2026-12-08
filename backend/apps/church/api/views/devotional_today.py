from django.utils import timezone
from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response

from ...models import DailyDevotional, DailyDevotionalTranslation
from ..exceptions import build_error_response
from ..querysets import build_translation_prefetch
from ..serializers import DevotionalDetailSerializer
from .base import ChurchBaseAPIView


class DevotionalTodayAPIView(ChurchBaseAPIView):
    """
    تأمل روز جاری را برمی‌گرداند؛ اگر برای امروز رکوردی ثبت نشده باشد،
    به‌طور هوشمند آخرین تأمل منتشرشده تا امروز را نمایش می‌دهد.
    """

    http_method_names = ('get', 'head', 'options')

    def get(self, request: Request, /) -> Response:
        language = self.get_request_language()
        ctx = self.get_serializer_context(request, language)
        today = timezone.localdate()

        devotional = (
            DailyDevotional.objects
            .filter(is_published=True, devotional_date__lte=today)
            .only('id', 'uuid', 'devotional_date', 'verse_reference', 'cover_image')
            .prefetch_related(
                build_translation_prefetch(
                    DailyDevotionalTranslation,
                    language,
                    only_fields=(
                        'id',
                        'devotional_id',
                        'language',
                        'title',
                        'excerpt',
                        'body',
                        'verse_text',
                        'prayer_prompt',
                    ),
                )
            )
            .order_by('-devotional_date', '-id')
            .first()
        )

        if devotional is None:
            return build_error_response(
                code='not_found',
                message='No daily devotional is available yet.',
                http_status=status.HTTP_404_NOT_FOUND,
            )

        return Response(DevotionalDetailSerializer(devotional, context=ctx).data, status=status.HTTP_200_OK)
