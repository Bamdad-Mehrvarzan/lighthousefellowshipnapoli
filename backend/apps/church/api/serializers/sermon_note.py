from rest_framework import serializers

from ...models import SermonNoteTemplate
from ...services import parse_sermon_note_points
from ..querysets import pick_translation
from .helpers import build_media_url, translated_attr


class SermonNoteListSerializer(serializers.Serializer):
    uuid = serializers.UUIDField(read_only=True)
    sermon_uuid = serializers.SerializerMethodField()
    speaker_name = serializers.CharField(read_only=True)
    service_date = serializers.DateField(read_only=True)
    scripture_reference = serializers.CharField(read_only=True)
    cover_image_url = serializers.SerializerMethodField()

    title = serializers.SerializerMethodField()
    subtitle = serializers.SerializerMethodField()
    points_count = serializers.SerializerMethodField()
    resolved_language = serializers.SerializerMethodField()

    def _tr(self, obj: SermonNoteTemplate):
        return pick_translation(obj, self.context['language'])

    def get_sermon_uuid(self, obj: SermonNoteTemplate) -> str | None:
        if obj.sermon_id is not None and obj.sermon is not None and obj.sermon.is_published:
            return str(obj.sermon.uuid)
        return None

    def get_cover_image_url(self, obj: SermonNoteTemplate) -> str | None:
        return build_media_url(obj.cover_image, self.context.get('request'))

    def get_title(self, obj: SermonNoteTemplate) -> str:
        return translated_attr(self._tr(obj), 'title')

    def get_subtitle(self, obj: SermonNoteTemplate) -> str:
        return translated_attr(self._tr(obj), 'subtitle')

    def get_points_count(self, obj: SermonNoteTemplate) -> int:
        markup = translated_attr(self._tr(obj), 'points_markup')
        return sum(1 for line in markup.splitlines() if line.strip())

    def get_resolved_language(self, obj: SermonNoteTemplate) -> str:
        tr = self._tr(obj)
        return tr.language if tr is not None else self.context['language']


class SermonNoteDetailSerializer(SermonNoteListSerializer):
    points = serializers.SerializerMethodField()

    def get_points(self, obj: SermonNoteTemplate) -> list[dict[str, object]]:
        markup = translated_attr(self._tr(obj), 'points_markup')
        if not markup:
            return []
        return [point.to_dict() for point in parse_sermon_note_points(markup)]
