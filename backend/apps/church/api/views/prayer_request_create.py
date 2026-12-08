from rest_framework import status
from rest_framework.request import Request
from rest_framework.response import Response

from ...models import PrayerRequest
from ..serializers import PrayerRequestCreateSerializer, PrayerRequestResponseSerializer
from ..throttling import PrayerRequestRateThrottle
from .base import ChurchBaseAPIView


class PrayerRequestCreateAPIView(ChurchBaseAPIView):
    http_method_names = ('post', 'options')
    throttle_classes = (PrayerRequestRateThrottle,)

    def post(self, request: Request, /) -> Response:
        serializer = PrayerRequestCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        language = self.get_request_language()
        prayer_request = PrayerRequest.objects.create(
            requester_name=serializer.validated_data['requester_name'],
            requester_email=serializer.validated_data['requester_email'],
            request_text=serializer.validated_data['request_text'],
            is_confidential=serializer.validated_data['is_confidential'],
            submitted_language=language,
        )

        return Response(
            PrayerRequestResponseSerializer(prayer_request).data,
            status=status.HTTP_201_CREATED,
        )
