from django.utils.translation import gettext_lazy as _

from rest_framework_simplejwt.authentication import JWTAuthentication
from rest_framework_simplejwt.exceptions import AuthenticationFailed, InvalidToken


class CustomJWTAuthentication(JWTAuthentication):

    def get_user(self, validated_token):
        user = super().get_user(validated_token)

        iat = validated_token.get("iat")
        if iat is None:
            raise InvalidToken(_("Token is missing the 'iat' claim."))

        if user.password_changed_at is not None:
            # تبدیل به ثانیه صحیح (int) برای تطابق دقیق با دقت ثانیه‌ای iat در JWT
            password_changed_ts = int(user.password_changed_at.timestamp())
            if int(iat) < password_changed_ts:
                raise AuthenticationFailed(
                    _("Token is no longer valid because the password was changed."),
                    code="password_changed",
                )

        return user
