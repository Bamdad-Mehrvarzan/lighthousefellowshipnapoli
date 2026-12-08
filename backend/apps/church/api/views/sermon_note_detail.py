from uuid import UUID

from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response

from ...models import SermonNoteTemplate, SermonNoteTemplateTranslation
from ..exceptions import build_error_response
from ..querysets import build_translation_prefetch
from ..serializers import SermonNoteDetailSerializer
from .base import ChurchBaseAPIView


class SermonNoteDetailAPIView(ChurchBaseAPIView):
    http_method_names = ('get', 'head', 'options')

    def get(self, request: Request, /, *, uuid: UUID) -> Response:
        language = self.get_request_language()
        ctx = self.get_serializer_context(request, language)

        template = (
            SermonNoteTemplate.objects
            .filter(uuid=uuid, is_published=True)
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
            .first()
        )

        if template is None:
            return build_error_response(
                code='not_found',
                message='Sermon note template not found.',
                http_status=status.HTTP_404_NOT_FOUND,
            )

        return Response(SermonNoteDetailSerializer(template, context=ctx).data, status=status.HTTP_200_OK)
