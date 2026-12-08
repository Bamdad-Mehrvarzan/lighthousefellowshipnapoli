from rest_framework import serializers

from ...models import DailyDevotional
from ..querysets import pick_translation
from .helpers import build_media_url, translated_attr


class DevotionalListSerializer(serializers.Serializer):
    uuid = serializers.UUIDField(read_only=True)
    devotional_date = serializers.DateField(read_only=True)
    verse_reference = serializers.CharField(read_only=True)
    cover_image_url = serializers.SerializerMethodField()

    title = serializers.SerializerMethodField()
    excerpt = serializers.SerializerMethodField()
    verse_text = serializers.SerializerMethodField()
    resolved_language = serializers.SerializerMethodField()

    def _tr(self, obj: DailyDevotional):
        return pick_translation(obj, self.context['language'])

    def get_cover_image_url(self, obj: DailyDevotional) -> str | None:
        return build_media_url(obj.cover_image, self.context.get('request'))

    def get_title(self, obj: DailyDevotional) -> str:
        return translated_attr(self._tr(obj), 'title')

    def get_excerpt(self, obj: DailyDevotional) -> str:
        return translated_attr(self._tr(obj), 'excerpt')

    def get_verse_text(self, obj: DailyDevotional) -> str:
        return translated_attr(self._tr(obj), 'verse_text')

    def get_resolved_language(self, obj: DailyDevotional) -> str:
        tr = self._tr(obj)
        return tr.language if tr is not None else self.context['language']


class DevotionalDetailSerializer(DevotionalListSerializer):
    body = serializers.SerializerMethodField()
    prayer_prompt = serializers.SerializerMethodField()

    def get_body(self, obj: DailyDevotional) -> str:
        return translated_attr(self._tr(obj), 'body')

    def get_prayer_prompt(self, obj: DailyDevotional) -> str:
        return translated_attr(self._tr(obj), 'prayer_prompt')
