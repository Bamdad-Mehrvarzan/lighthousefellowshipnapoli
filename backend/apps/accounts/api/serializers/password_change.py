from django.contrib.auth import get_user_model, password_validation
from django.contrib.auth.password_validation import validate_password
from django.views.decorators.debug import sensitive_variables
from django.utils.translation import gettext_lazy as _
from django.core.exceptions import ValidationError
from rest_framework import serializers
from rest_framework_simplejwt.exceptions import AuthenticationFailed
from rest_framework_simplejwt.serializers import TokenRefreshSerializer
from rest_framework_simplejwt.settings import api_settings

User = get_user_model()


class CustomTokenRefreshSerializer(TokenRefreshSerializer):
    def validate(self, attrs: dict) -> dict:
        refresh = self.token_class(attrs["refresh"])
        user_id = refresh.get(api_settings.USER_ID_CLAIM)
        iat = refresh.get("iat")

        user = User.objects.filter(
            **{api_settings.USER_ID_FIELD: user_id},
            is_active=True,
        ).first()

        if user is None:
            raise AuthenticationFailed(
                _("User not found or inactive."),
                code="user_inactive",
            )

        if (
            user.password_changed_at is not None
            and iat is not None
            and int(iat) < int(user.password_changed_at.timestamp())
        ):
            raise AuthenticationFailed(
                _("Token is no longer valid because the password was changed."),
                code="password_changed",
            )

        return super().validate(attrs)


# from django.contrib.auth.forms
from django.contrib.auth import urls


class PasswordChangeSerializer(serializers.Serializer):

    old_password = serializers.CharField( # blank ? Style?
        required=True,
        trim_whitespace=False,
        write_only=True,
    )
    new_password = serializers.CharField(
        required=True,
        trim_whitespace=False,
        write_only=True,
    )

    def __init__(self,*args, **kwargs):
        super().__init__(*args, **kwargs)
        self.user = self.context['user']

    @sensitive_variables('old_password')
    def validate_old_password(self, value):
        """
        Validate that the old_password field is correct.
        """

        if not self.user.check_password(value):
            raise serializers.ValidationError(
                _('Your old password was entered incorrectly. Please enter it again.')
            )
        return value

    def validate(self, data):

        old_password = data['old_password']
        new_password = data['new_password']
    
        if new_password == old_password:
            raise serializers.ValidationError(
                {'new_password': _('New password must be different from the current password.')}
            )

        try:
            password_validation.validate_password(new_password, self.user)
        except ValidationError as error: # from exec mikhad?
            raise serializers.ValidationError({'new_password': error.messages})

        return data