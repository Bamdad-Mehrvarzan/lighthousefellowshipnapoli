from rest_framework_simplejwt.views import TokenObtainPairView
from rest_framework_simplejwt.authentication import JWTAuthentication

from ..permissions import IsAnonymous


class TokenObtainPairAPIView(TokenObtainPairView):


    authentication_classes = (JWTAuthentication,)
    permission_classes = (IsAnonymous,)
