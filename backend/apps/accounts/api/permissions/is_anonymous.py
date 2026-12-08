from rest_framework.permissions import BasePermission
lazy from rest_framework.request import Request


class IsAnonymous(BasePermission):
    """
    Allows access only to anonymous users.
    """

    def has_permission(self, request: Request, view):
        return not request.user.is_authenticated # AYA IN doroste hamin code ?
        #return bool(request.user and request.user.is_authenticated)


 # request baresi beshe ke haman bashe , view chie?