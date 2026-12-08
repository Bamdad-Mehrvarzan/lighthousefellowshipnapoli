from django.db.models import Q
from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response

from ...models import Sermon, SermonTranslation
from ..pagination import paginate_queryset
from ..querysets import build_translation_prefetch
from ..serializers import SermonListSerializer
from .base import ChurchBaseAPIView


class SermonListAPIView(ChurchBaseAPIView):
    http_method_names = ('get', 'head', 'options')

    def get(self, request: Request, /) -> Response:
        language = self.get_request_language()
        ctx = self.get_serializer_context(request, language)
        search = request.query_params.get('search', '').strip()

        queryset = Sermon.objects.filter(is_published=True)
        if search:
            queryset = queryset.filter(
                Q(translations__title__icontains=search)
                | Q(speaker_name__icontains=search)
                | Q(scripture_reference__icontains=search)
            ).distinct()

        queryset = (
            queryset
            .select_related('note_template')
            .only(
                'id',
                'uuid',
                'speaker_name',
                'preached_on',
                'scripture_reference',
                'duration_minutes',
                'cover_image',
                'audio_file',
                'video_url',
                'note_template__id',
                'note_template__uuid',
                'note_template__is_published',
            )
            .prefetch_related(
                build_translation_prefetch(
                    SermonTranslation,
                    language,
                    only_fields=('id', 'sermon_id', 'language', 'title', 'series_name'),
                )
            )
            .order_by('-preached_on', '-id')
        )

        page_data = paginate_queryset(request, queryset)
        serialized = SermonListSerializer(page_data.items, many=True, context=ctx).data
        return Response(page_data.build_response_dict(serialized), status=status.HTTP_200_OK)
