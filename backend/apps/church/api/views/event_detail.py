from uuid import UUID

from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response

from ...models import Event, EventTranslation
from ..exceptions import build_error_response
from ..querysets import build_translation_prefetch
from ..serializers import EventDetailSerializer
from .base import ChurchBaseAPIView


class EventDetailAPIView(ChurchBaseAPIView):
    http_method_names = ('get', 'head', 'options')

    def get(self, request: Request, /, *, uuid: UUID) -> Response:
        language = self.get_request_language()
        ctx = self.get_serializer_context(request, language)

        event = (
            Event.objects
            .filter(uuid=uuid, is_published=True)
            .only(
                'id',
                'uuid',
                'category',
                'starts_at',
                'ends_at',
                'location_name',
                'location_address',
                'is_recurring',
                'is_featured',
                'cover_image',
            )
            .prefetch_related(
                build_translation_prefetch(
                    EventTranslation,
                    language,
                    only_fields=(
                        'id',
                        'event_id',
                        'language',
                        'title',
                        'short_description',
                        'description',
                        'recurrence_label',
                    ),
                )
            )
            .first()
        )

        if event is None:
            return build_error_response(
                code='not_found',
                message='Event not found.',
                http_status=status.HTTP_404_NOT_FOUND,
            )

        return Response(EventDetailSerializer(event, context=ctx).data, status=status.HTTP_200_OK)
