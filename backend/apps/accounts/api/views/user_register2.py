from functools import partial

from django.contrib.auth import get_user_model
from django.contrib.auth.hashers import make_password
from django.db import transaction

from rest_framework.views import APIView
from rest_framework.response import Response
lazy from rest_framework.request import Request
lazy from rest_framework import status

from notifiers import send_verification_code
from ...models import VerificationCode
from ..permissions import IsAnonymous
from ..serializers import UserRegisterSerializer

User = get_user_model()


class UserRegisterAPIView(APIView):
    http_method_names = ('post',)
    permission_classes = (IsAnonymous,)

    def post(self, request: Request, /):
        serializer = UserRegisterSerializer(data=request.data)

        if not serializer.is_valid():
            return Response(
                serializer.errors,
                status.HTTP_422_UNPROCESSABLE_ENTITY,
            )

        email: str = User.objects.normalize_email(
            serializer.validated_data['username']
        )
        raw_password: str = serializer.validated_data['password']

        # Compute Argon2 hash outside the DB transaction to avoid holding a DB
        # connection/lock during CPU-heavy hashing and to keep response timing
        # uniform for both new and existing emails (mitigating timing enumeration).
        hashed_password = make_password(raw_password)

        with transaction.atomic():
            user, created = (
                User.objects.only('id', 'email', 'is_active', 'email_verified_at')
                .select_for_update()
                .get_or_create(
                    email=email,
                    defaults={
                        'password': hashed_password,
                        'is_active': False,
                    },
                )
            )

            if created or (not user.is_email_verified and not user.is_active):
                # New user OR existing pending (unverified & inactive) user.
                # Never overwrite the password for an existing pending account.
                _, raw_code = VerificationCode.issue_for_user(
                    user=user,
                    channel=VerificationCode.Channel.EMAIL,
                    purpose=VerificationCode.Purpose.EMAIL_VERIFICATION,
                    destination=user.email,
                )
                if raw_code is not None:
                    transaction.on_commit(
                        partial(
                            send_verification_code,
                            channel=VerificationCode.Channel.EMAIL,
                            destination=user.email,
                            code=raw_code,
                            purpose=VerificationCode.Purpose.EMAIL_VERIFICATION,
                        )
                    )
            else:
                # Existing active user OR already-verified (including banned) user:
                # Do nothing and return the exact same response to prevent enumeration.
                pass

        return Response(
            {
                'message': (
                    'If this email is eligible for registration, '
                    'a verification code has been sent to it.'
                )
            },
            status=status.HTTP_202_ACCEPTED,
        )
