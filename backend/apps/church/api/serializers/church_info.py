from rest_framework import serializers

from ...models import ChurchInfo, CoreBelief
from ..querysets import pick_translation
from .helpers import translated_attr


class CoreBeliefSerializer(serializers.Serializer):
    uuid = serializers.UUIDField(read_only=True)
    order = serializers.IntegerField(read_only=True)
    scripture_references = serializers.CharField(read_only=True)
    title = serializers.SerializerMethodField()
    summary = serializers.SerializerMethodField()
    resolved_language = serializers.SerializerMethodField()

    def _tr(self, obj: CoreBelief):
        return pick_translation(obj, self.context['language'])

    def get_title(self, obj: CoreBelief) -> str:
        return translated_attr(self._tr(obj), 'title')

    def get_summary(self, obj: CoreBelief) -> str:
        return translated_attr(self._tr(obj), 'summary')

    def get_resolved_language(self, obj: CoreBelief) -> str:
        tr = self._tr(obj)
        return tr.language if tr is not None else self.context['language']


class ChurchInfoSerializer(serializers.Serializer):
    uuid = serializers.UUIDField(read_only=True)
    church_name = serializers.CharField(read_only=True)
    pastors_name = serializers.CharField(read_only=True)
    address = serializers.CharField(read_only=True)
    latitude = serializers.FloatField(read_only=True)
    longitude = serializers.FloatField(read_only=True)
    phone_number = serializers.CharField(read_only=True)
    whatsapp_number = serializers.CharField(read_only=True)
    email = serializers.EmailField(read_only=True)
    website_url = serializers.URLField(read_only=True)
    facebook_url = serializers.URLField(read_only=True)
    instagram_url = serializers.URLField(read_only=True)
    youtube_url = serializers.URLField(read_only=True)
    giving_url = serializers.URLField(read_only=True)
    sunday_worship_time = serializers.CharField(read_only=True)
    wednesday_bible_study_time = serializers.CharField(read_only=True)

    tagline = serializers.SerializerMethodField()
    subtitle = serializers.SerializerMethodField()
    about_summary = serializers.SerializerMethodField()
    mission_statement = serializers.SerializerMethodField()
    pastors_bio = serializers.SerializerMethodField()
    directions_note = serializers.SerializerMethodField()
    esl_course_info = serializers.SerializerMethodField()
    giving_info = serializers.SerializerMethodField()
    resolved_language = serializers.SerializerMethodField()

    def _tr(self, obj: ChurchInfo):
        return pick_translation(obj, self.context['language'])

    def get_tagline(self, obj: ChurchInfo) -> str:
        return translated_attr(self._tr(obj), 'tagline')

    def get_subtitle(self, obj: ChurchInfo) -> str:
        return translated_attr(self._tr(obj), 'subtitle')

    def get_about_summary(self, obj: ChurchInfo) -> str:
        return translated_attr(self._tr(obj), 'about_summary')

    def get_mission_statement(self, obj: ChurchInfo) -> str:
        return translated_attr(self._tr(obj), 'mission_statement')

    def get_pastors_bio(self, obj: ChurchInfo) -> str:
        return translated_attr(self._tr(obj), 'pastors_bio')

    def get_directions_note(self, obj: ChurchInfo) -> str:
        return translated_attr(self._tr(obj), 'directions_note')

    def get_esl_course_info(self, obj: ChurchInfo) -> str:
        return translated_attr(self._tr(obj), 'esl_course_info')

    def get_giving_info(self, obj: ChurchInfo) -> str:
        return translated_attr(self._tr(obj), 'giving_info')

    def get_resolved_language(self, obj: ChurchInfo) -> str:
        tr = self._tr(obj)
        return tr.language if tr is not None else self.context['language']
