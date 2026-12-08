from django.utils import timezone
from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response

from ...models import (
    ChurchInfo,
    ChurchInfoTranslation,
    DailyDevotional,
    DailyDevotionalTranslation,
    Event,
    EventTranslation,
    Sermon,
    SermonNoteTemplate,
    SermonNoteTemplateTranslation,
    SermonTranslation,
)
from ..querysets import build_translation_prefetch
from ..serializers import (
    ChurchInfoSerializer,
    DevotionalListSerializer,
    EventListSerializer,
    SermonListSerializer,
    SermonNoteListSerializer,
)
from .base import ChurchBaseAPIView


class ChurchHomeAPIView(ChurchBaseAPIView):
    http_method_names = ('get', 'head', 'options')

    def get(self, request: Request, /) -> Response:
        language = self.get_request_language()
        ctx = self.get_serializer_context(request, language)
        now = timezone.now()
        today = timezone.localdate()

        church_info = (
            ChurchInfo.objects
            .prefetch_related(
                build_translation_prefetch(
                    ChurchInfoTranslation,
                    language,
                    only_fields=(
                        'id',
                        'church_info_id',
                        'language',
                        'tagline',
                        'subtitle',
                        'about_summary',
                        'mission_statement',
                        'pastors_bio',
                        'directions_note',
                        'esl_course_info',
                        'giving_info',
                    ),
                )
            )
            .first()
        )

        upcoming_events = list(
            Event.objects
            .filter(is_published=True, starts_at__gte=now)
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
            .order_by('-is_featured', 'starts_at', 'id')[:6]
        )

        today_devotional = (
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
            .first()
        )

        latest_sermons = list(
            Sermon.objects
            .filter(is_published=True)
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
            .order_by('-preached_on', '-id')[:4]
        )

        latest_sermon_note = (
            SermonNoteTemplate.objects
            .filter(is_published=True)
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
            .first()
        )

        return Response(
            {
                'language': language,
                'church_info': (
                    ChurchInfoSerializer(church_info, context=ctx).data
                    if church_info is not None
                    else None
                ),
                'upcoming_events': EventListSerializer(upcoming_events, many=True, context=ctx).data,
                'today_devotional': (
                    DevotionalListSerializer(today_devotional, context=ctx).data
                    if today_devotional is not None
                    else None
                ),
                'latest_sermons': SermonListSerializer(latest_sermons, many=True, context=ctx).data,
                'latest_sermon_note': (
                    SermonNoteListSerializer(latest_sermon_note, context=ctx).data
                    if latest_sermon_note is not None
                    else None
                ),
            },
            status=status.HTTP_200_OK,
        )
