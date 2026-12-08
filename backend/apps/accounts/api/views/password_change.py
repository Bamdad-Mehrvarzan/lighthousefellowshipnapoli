from django.db import transaction
from django.utils import timezone
from django.utils.decorators import method_decorator
from django.views.decorators.debug import sensitive_post_parameters
from rest_framework import status
from rest_framework.request import Request
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView
from django.contrib.auth import get_user_model

from rest_framework_simplejwt.token_blacklist.models import (
    BlacklistedToken,
    OutstandingToken,
)

from ..serializers import PasswordChangeSerializer


from rest_framework_simplejwt.tokens import RefreshToken

User = get_user_model()


@method_decorator([sensitive_post_parameters()], name='dispatch')
class PasswordChangeAPIView(APIView):

    permission_classes = [IsAuthenticated]

    serializer_class = PasswordChangeSerializer

    def post(self, request: Request, /):

        serializer =self.serializer_class(
            data=request.data,
            context={'user': request.user},
        )
        serializer.is_valid(raise_exception=True)

        # اگر می‌خواهید کاربر روی همین دستگاه لاگین بماند issue_new_tokens=True
        # اگر می‌خواهید از همه دستگاه‌ها (شامل همین دستگاه) خارج شود False بگذارید
        tokens = self.change_user_password(
            user=request.user,
            new_password=serializer.validated_data['new_password'],
            issue_new_tokens=True,
        )

        return Response(
            {
                "detail": "Password changed successfully.",
                "tokens": tokens,
            },
            status=status.HTTP_200_OK,
        )

    def change_user_password(
        self,
        *,
        user,
        new_password: str,
        issue_new_tokens: bool = True,
    ) -> dict | None:
        """
        رمز عبور را تغییر می‌دهد، تمام توکن‌های قبلی (Access و Refresh) را باطل می‌کند
        و در صورت نیاز یک جفت توکن جدید برای دستگاه فعلی صادر می‌کند.
        """
        with transaction.atomic():
            locked_user = User.objects.select_for_update().get(pk=user.pk)

            locked_user.set_password(new_password)
            locked_user.password_changed_at = timezone.now()
            locked_user.save(update_fields=['password', 'password_changed_at', 'updated_at'])

            self.blacklist_all_user_tokens(locked_user)

            if not issue_new_tokens:
                return None

            refresh = RefreshToken.for_user(locked_user)
            return {
                "refresh": str(refresh),
                "access": str(refresh.access_token),
            }

    def blacklist_all_user_tokens(self, user) -> int:
        """
        تمام Refresh Tokenهای منقضی‌نشده و Blacklist‌نشده کاربر را
        با یک کوئری INSERT یکجا در PostgreSQL باطل می‌کند.
        """
        now = timezone.now()
        active_tokens = OutstandingToken.objects.filter(
            user=user,
            expires_at__gt=now,
            blacklistedtoken__isnull=True,
        )

        blacklisted_objs = [BlacklistedToken(token=token) for token in active_tokens]
        if not blacklisted_objs:
            return 0

        created = BlacklistedToken.objects.bulk_create(
            blacklisted_objs,
            ignore_conflicts=True,
        )
        return len(created)
