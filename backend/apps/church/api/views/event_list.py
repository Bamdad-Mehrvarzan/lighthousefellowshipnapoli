from django.utils import timezone
from rest_framework import status
from rest_framework.exceptions import ValidationError
from rest_framework.request import Request
from rest_framework.response import Response

from ...models import Event, EventTranslation
from ..pagination import paginate_queryset
from ..querysets import build_translation_prefetch
from ..serializers import EventListSerializer
from .base import ChurchBaseAPIView

_VALID_SCOPES = frozenset({'upcoming', 'past', 'all'})


class EventListAPIView(ChurchBaseAPIView):
    http_method_names = ('get', 'head', 'options')

    def get(self, request: Request, /) -> Response:
        language = self.get_request_language()
        ctx = self.get_serializer_context(request, language)

        category = request.query_params.get('category', '').strip().lower()
        scope = request.query_params.get('scope', 'upcoming').strip().lower()

        if category and category not in Event.Category.values:
            raise ValidationError(
                {'category': f'Invalid category. Allowed values: {", ".join(Event.Category.values)}.'}
            )
        if scope not in _VALID_SCOPES:
            raise ValidationError(
                {'scope': f'Invalid scope. Allowed values: {", ".join(sorted(_VALID_SCOPES))}.'}
            )

        queryset = Event.objects.filter(is_published=True)

        if category:
            queryset = queryset.filter(category=category)

        now = timezone.now()
        if scope == 'upcoming':
            queryset = queryset.filter(starts_at__gte=now).order_by('starts_at', 'id')
        elif scope == 'past':
            queryset = queryset.filter(starts_at__lt=now).order_by('-starts_at', '-id')
        else:
            queryset = queryset.order_by('starts_at', 'id')

        queryset = (
            queryset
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
                        'recurrence_label',
                    ),
                )
            )
        )

        page_data = paginate_queryset(request, queryset)
        serialized = EventListSerializer(page_data.items, many=True, context=ctx).data
        return Response(page_data.build_response_dict(serialized), status=status.HTTP_200_OK)
