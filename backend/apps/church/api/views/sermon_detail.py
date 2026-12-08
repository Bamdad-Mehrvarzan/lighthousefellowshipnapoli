from uuid import UUID

from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response

from ...models import Sermon, SermonTranslation
from ..exceptions import build_error_response
from ..querysets import build_translation_prefetch
from ..serializers import SermonDetailSerializer
from .base import ChurchBaseAPIView


class SermonDetailAPIView(ChurchBaseAPIView):
    http_method_names = ('get', 'head', 'options')

    def get(self, request: Request, /, *, uuid: UUID) -> Response:
        language = self.get_request_language()
        ctx = self.get_serializer_context(request, language)

        sermon = (
            Sermon.objects
            .filter(uuid=uuid, is_published=True)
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
                    only_fields=('id', 'sermon_id', 'language', 'title', 'series_name', 'summary'),
                )
            )
            .first()
        )

        if sermon is None:
            return build_error_response(
                code='not_found',
                message='Sermon not found.',
                http_status=status.HTTP_404_NOT_FOUND,
            )

        return Response(SermonDetailSerializer(sermon, context=ctx).data, status=status.HTTP_200_OK)
