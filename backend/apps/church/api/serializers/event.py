from rest_framework import serializers

from ...models import Event
from ..querysets import pick_translation
from .helpers import build_media_url, translated_attr


class EventListSerializer(serializers.Serializer):
    uuid = serializers.UUIDField(read_only=True)
    category = serializers.CharField(read_only=True)
    starts_at = serializers.DateTimeField(read_only=True)
    ends_at = serializers.DateTimeField(read_only=True, allow_null=True)
    location_name = serializers.CharField(read_only=True)
    location_address = serializers.CharField(read_only=True)
    is_recurring = serializers.BooleanField(read_only=True)
    is_featured = serializers.BooleanField(read_only=True)
    cover_image_url = serializers.SerializerMethodField()

    title = serializers.SerializerMethodField()
    short_description = serializers.SerializerMethodField()
    recurrence_label = serializers.SerializerMethodField()
    resolved_language = serializers.SerializerMethodField()

    def _tr(self, obj: Event):
        return pick_translation(obj, self.context['language'])

    def get_cover_image_url(self, obj: Event) -> str | None:
        return build_media_url(obj.cover_image, self.context.get('request'))

    def get_title(self, obj: Event) -> str:
        return translated_attr(self._tr(obj), 'title')

    def get_short_description(self, obj: Event) -> str:
        return translated_attr(self._tr(obj), 'short_description')

    def get_recurrence_label(self, obj: Event) -> str:
        return translated_attr(self._tr(obj), 'recurrence_label')

    def get_resolved_language(self, obj: Event) -> str:
        tr = self._tr(obj)
        return tr.language if tr is not None else self.context['language']


class EventDetailSerializer(EventListSerializer):
    description = serializers.SerializerMethodField()

    def get_description(self, obj: Event) -> str:
        return translated_attr(self._tr(obj), 'description')
