from rest_framework import serializers

from ...models import PrayerRequest


class PrayerRequestCreateSerializer(serializers.Serializer):
    requester_name = serializers.CharField(
        required=False,
        allow_blank=True,
        default='',
        max_length=PrayerRequest._meta.get_field('requester_name').max_length,
        trim_whitespace=True,
    )
    requester_email = serializers.EmailField(
        required=False,
        allow_blank=True,
        default='',
        max_length=PrayerRequest._meta.get_field('requester_email').max_length,
    )
    request_text = serializers.CharField(
        required=True,
        allow_blank=False,
        min_length=5,
        max_length=2000,
        trim_whitespace=True,
    )
    is_confidential = serializers.BooleanField(
        required=False,
        default=True,
    )

    def validate_requester_email(self, value: str) -> str:
        return value.strip().lower()


class PrayerRequestResponseSerializer(serializers.Serializer):
    uuid = serializers.UUIDField(read_only=True)
    is_confidential = serializers.BooleanField(read_only=True)
    submitted_language = serializers.CharField(read_only=True)
    created_at = serializers.DateTimeField(read_only=True)
