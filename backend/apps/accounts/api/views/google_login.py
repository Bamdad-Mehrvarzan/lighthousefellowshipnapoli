import logging

from django.conf import settings
from rest_framework import serializers, status
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework_simplejwt.tokens import RefreshToken

from ..services.google import login_or_register_with_google, verify_google_id_token, SocialAccountConflictError

logger = logging.getLogger(__name__)


class GoogleLoginSerializer(serializers.Serializer):
    id_token = serializers.CharField(
        required=True,
        allow_blank=False,
        trim_whitespace=True,
        write_only=True,
    )


class GoogleLoginAPIView(APIView):

    authentication_classes = ()
    permission_classes = (AllowAny,)

    def post(self, request, /):
        serializer = GoogleLoginSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        token = serializer.validated_data['id_token']

        try:
            payload = verify_google_id_token(
                token=token,
                audience=settings.GOOGLE_ALLOWED_CLIENT_IDS,
            )
        except ConnectionError:
            logger.exception('Failed to reach Google authentication servers.')
            return Response(
                {'detail': 'سرویس احراز هویت گوگل موقتاً در دسترس نیست. لطفاً کمی بعد دوباره تلاش کنید.'},
                status=status.HTTP_503_SERVICE_UNAVAILABLE,
            )
        except ValueError:
            return Response(
                {'detail': 'توکن گوگل نامعتبر یا منقضی شده است.'},
                status=status.HTTP_401_UNAUTHORIZED,
            )
        except PermissionError:
            return Response(
                {'detail': 'ایمیل حساب گوگل شما تأیید نشده است.'},
                status=status.HTTP_403_FORBIDDEN,
            )

        try:
            user, is_new_user = login_or_register_with_google(payload)
        except PermissionError:
            return Response(
                {'detail': 'حساب کاربری شما غیرفعال شده است.'},
                status=status.HTTP_403_FORBIDDEN,
            )
        except SocialAccountConflictError:
            return Response(
                {'detail': 'حساب کاربری شما غیرفعال شده است.'},
                status.HTTP_409_CONFLICT,
            )

        refresh = RefreshToken.for_user(user)
        return Response(
            {
                'access': str(refresh.access_token),
                'refresh': str(refresh),
                'is_new_user': is_new_user,
            },
            status=status.HTTP_201_CREATED if is_new_user else status.HTTP_200_OK,
        )
