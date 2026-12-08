from django.db.models import Q
from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response

from ...models import SermonNoteTemplate, SermonNoteTemplateTranslation
from ..pagination import paginate_queryset
from ..querysets import build_translation_prefetch
from ..serializers import SermonNoteListSerializer
from .base import ChurchBaseAPIView


class SermonNoteListAPIView(ChurchBaseAPIView):
    http_method_names = ('get', 'head', 'options')

    def get(self, request: Request, /) -> Response:
        language = self.get_request_language()
        ctx = self.get_serializer_context(request, language)
        search = request.query_params.get('search', '').strip()

        queryset = SermonNoteTemplate.objects.filter(is_published=True)
        if search:
            queryset = queryset.filter(
                Q(translations__title__icontains=search)
                | Q(speaker_name__icontains=search)
                | Q(scripture_reference__icontains=search)
            ).distinct()

        queryset = (
            queryset
            .select_related('sermon')
            .only(
                'id',
                'uuid',
                'sermon_id',
                'speaker_name',
                'service_date',
                'scripture_reference',
                'cover_image',
                'sermon__id',
                'sermon__uuid',
                'sermon__is_published',
            )
            .prefetch_related(
                build_translation_prefetch(
                    SermonNoteTemplateTranslation,
                    language,
                    only_fields=('id', 'template_id', 'language', 'title', 'subtitle', 'points_markup'),
                )
            )
            .order_by('-service_date', '-id')
        )

        page_data = paginate_queryset(request, queryset)
        serialized = SermonNoteListSerializer(page_data.items, many=True, context=ctx).data
        return Response(page_data.build_response_dict(serialized), status=status.HTTP_200_OK)
