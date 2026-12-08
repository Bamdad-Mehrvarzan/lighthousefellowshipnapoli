from django.contrib.auth import get_user_model
from django.db import IntegrityError, transaction
from django.utils.translation import gettext_lazy as _
from django.contrib.auth.hashers import make_password

from rest_framework.views import APIView
from rest_framework.response import Response
lazy from rest_framework.request import Request # lazy bashe ya na , va inke hatman hamin request has?
lazy from rest_framework import status

from ..serializers import UserRegisterSerializer

from rest_framework.permissions import AllowAny
from ..permissions import IsAnonymous

from notifiers import send_verification_email


User = get_user_model()

# deghat shavad masalan in aslan translation laem nadarad ethtemalan pas dar i18 nabashe
# i18n dar drf spectacular chejuri mishe?
# CORS ? CSRF TRUSTED OROGIINS ? faghat az iOS ya faghat az android bashe?
# regisger bashe ya create ? package haye amade negah shavad ke chegoone piade saiz kardan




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

        email: str = serializer.validated_data['username']
        password = serializer.validated_data['password']

        email = User.objects.normalize_email(email)

        # Do we need to send other arguments to select_for_updated() ?
        # Do we need to send other arguments to atomic() method in transaction.atomic() ?
        # If I should use transaction.on_commit, should I put the in transaction block ? ( considering it is not a database operation)
        # Is it okay to use only() ? because I only need 'is_active' and 'id' when the object exist ! and if the object is created , does it have affect on the query?
        with transaction.atomic():
            user, created = User.objects.only('id', 'is_active', 'email', 'email_verified_at').select_for_update().get_or_create(
                email=email,
                defaults={
                    'password': make_password(password),  # password haye yeksan be che shekl mishan?
                    'is_active': False,
                    },
            )

            print(user)
            # code generate
            # zakire kone -> baraye kie in user
            # befrest


        

            # Do we need transaction on_commit for background task ?
            if created:
                # 1. New user: Trigger background task to send the FIRST verification email.
                    transaction.on_commit(
                        lambda: send_verification_email(user.email)
                    )

            elif user.is_email_verified:
                # 2. Existing ACTIVE user: Do nothing.
                # Returning the same success message prevents enumeration.
                pass
            else: # agar active nabashe chi? tarikhe expiry check beshe
                # 3. Existing INACTIVE user: Resend the verification email.
                    # WARNING: Do not update the password here! If an attacker registers 
                    # with an existing inactive email, updating the password would 
                    # compromise the original owner's pending account.
                    transaction.on_commit(
                        lambda: send_verification_email(user.email)
                    )


        # To prevent information leakage, the message sent is the same in all cases.
        # If needed, we can log each case separately.
        # Are the status code (status.HTTP_202_ACCEPTED) and message proper here ?
        # in ham bayad bere tooye on
        return Response({
            'message': 'If this username does not already exist, an activation email will be sent to it.'
        }, status=status.HTTP_202_ACCEPTED)


        # print(serializer)
        # print(serializer.validated_data)
        # print(serializer.data)
        # # print(serializer.errors)
