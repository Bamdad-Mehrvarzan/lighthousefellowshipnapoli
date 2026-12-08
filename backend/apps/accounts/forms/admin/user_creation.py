from django.contrib.auth.forms import (
    SetUnusablePasswordMixin,
    BaseUserCreationForm
)

from ...models import User


class CustomBaseUserCreationForm(BaseUserCreationForm):
    """
    A form that creates a user, with no privileges, from the given email and
    password.

    This is the documented base class for customizing the user creation form.
    It should be kept mostly unchanged to ensure consistency and compatibility.
    """

    class Meta:
        model = User
        fields = ('email',)


class CustomUserCreationForm(CustomBaseUserCreationForm):

    pass


class CustomAdminUserCreationForm(SetUnusablePasswordMixin, CustomUserCreationForm):

    usable_password = SetUnusablePasswordMixin.create_usable_password_field()

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields['password1'].required = False
        self.fields['password2'].required = False
