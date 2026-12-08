from rest_framework import serializers

from ...models import Sermon
from ..querysets import pick_translation
from .helpers import build_media_url, translated_attr


class SermonListSerializer(serializers.Serializer):
    uuid = serializers.UUIDField(read_only=True)
    speaker_name = serializers.CharField(read_only=True)
    preached_on = serializers.DateField(read_only=True)
    scripture_reference = serializers.CharField(read_only=True)
    duration_minutes = serializers.IntegerField(read_only=True, allow_null=True)
    cover_image_url = serializers.SerializerMethodField()
    audio_url = serializers.SerializerMethodField()
    video_url = serializers.URLField(read_only=True)
    note_template_uuid = serializers.SerializerMethodField()

    title = serializers.SerializerMethodField()
    series_name = serializers.SerializerMethodField()
    resolved_language = serializers.SerializerMethodField()

    def _tr(self, obj: Sermon):
        return pick_translation(obj, self.context['language'])

    def get_cover_image_url(self, obj: Sermon) -> str | None:
        return build_media_url(obj.cover_image, self.context.get('request'))

    def get_audio_url(self, obj: Sermon) -> str | None:
        return build_media_url(obj.audio_file, self.context.get('request'))

    def get_note_template_uuid(self, obj: Sermon) -> str | None:
        # دسترسی ایمن به رابطه معکوس OneToOne از طریق Prefetch/select_related
        note_template = getattr(obj, 'note_template', None)
        if note_template is not None and note_template.is_published:
            return str(note_template.uuid)
        return None

    def get_title(self, obj: Sermon) -> str:
        return translated_attr(self._tr(obj), 'title')

    def get_series_name(self, obj: Sermon) -> str:
        return translated_attr(self._tr(obj), 'series_name')

    def get_resolved_language(self, obj: Sermon) -> str:
        tr = self._tr(obj)
        return tr.language if tr is not None else self.context['language']


class SermonDetailSerializer(SermonListSerializer):
    summary = serializers.SerializerMethodField()

    def get_summary(self, obj: Sermon) -> str:
        return translated_attr(self._tr(obj), 'summary')
