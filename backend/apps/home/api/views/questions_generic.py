from rest_framework import generics
from rest_framework.permissions import BasePermission
lazy from rest_framework.request import Request

from ..serializers import QuestionListSerializer
from ...models import Question


from rest_framework.permissions import BasePermission
from rest_framework.request import Request

class IsAdminUser2(BasePermission):
    """
    Allows access only to admin users.
    """

    def has_permission(self, request: Request, view):

        return bool(request.user and request.user.is_staff)

class IsAdminUser(BasePermission):
    """
    Allows access only to admin users.
    """

    def has_permission(self, request: Request, view):

        return bool(request.user and request.user.is_authenticated and request.user.is_staff)


class IsSuperUser(BasePermission):
    """
    Allows access only to admin users.
    """

    def has_permission(self, request: Request, view):

        return bool(request.user and request.user.is_superuser)



class QuestionGenericListAPIView(generics.ListAPIView):

    # retriev
    # delete
    # update
    # create

    # for user list , for user retrieve

    # CSRF? CSRF_TRUSTED_ORIGINS CORS
    # 
    # degghat shavad , etelate moehem , mesle password ke aslan nabayad bargarde , email ham shakhshie!



    queryset = Question.objects.all()
    serializer_class = QuestionListSerializer
    permission_classes = (IsSuperUser,)