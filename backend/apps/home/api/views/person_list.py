from rest_framework.views import APIView
from rest_framework.request import Request
from rest_framework.response import Response
from rest_framework import status

from ...models import Person
from ..serializers import PersonListSerializer, PersonListMSSerializer


class PersonListAPIView(APIView):

    def get(self, request: Request, /):

        persons = Person.objects.all()

        serializer = PersonListSerializer(instance=persons, many=True)

        return Response(
            serializer.data,
            status.HTTP_200_OK,
        )


class PersonListMSAPIView(APIView):

    def get(self, request: Request, /):

        persons = Person.objects.all()

        serializer = PersonListMSSerializer(instance=persons, many=True)

        return Response(
            serializer.data,
            status.HTTP_200_OK,
        )


class PersonListValAPIView(APIView): #CursorPagination or other pagination

    http_method_names = ('get', 'head')

    def get(self, request: Request, /):

        persons = Person.objects.values(
            'uuid',
            'name',
            'age',
            'email',
            'created_at',
            'updated_at',
            ).order_by('-created_at', '-id')

        return Response(
            persons,
            status.HTTP_200_OK,
        )
