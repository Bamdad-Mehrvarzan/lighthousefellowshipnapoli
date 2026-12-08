from rest_framework.permissions import BasePermission
from rest_framework.request import Request


class IsSuperUser(BasePermission):
    """
    Allows access only to super users.
    """

    def has_permission(self, request: Request, view):

        return bool(request.user and request.user.is_superuser)


# is authentitaced

# is_Staff or ReadOnly