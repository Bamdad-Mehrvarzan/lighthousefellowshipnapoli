from django.utils import timezone
from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response

from ...models import DailyDevotional, DailyDevotionalTranslation
from ..pagination import paginate_queryset
from ..querysets import build_translation_prefetch
from ..serializers import DevotionalListSerializer
from .base import ChurchBaseAPIView


class DevotionalListAPIView(ChurchBaseAPIView):
    http_method_names = ('get', 'head', 'options')

    def get(self, request: Request, /) -> Response:
        language = self.get_request_language()
        ctx = self.get_serializer_context(request, language)
        today = timezone.localdate()

        queryset = (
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
                        'verse_text',
                    ),
                )
            )
            .order_by('-devotional_date', '-id')
        )

        page_data = paginate_queryset(request, queryset)
        serialized = DevotionalListSerializer(page_data.items, many=True, context=ctx).data
        return Response(page_data.build_response_dict(serialized), status=status.HTTP_200_OK)
