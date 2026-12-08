from uuid import UUID

from rest_framework.views import APIView
from rest_framework.request import Request
from rest_framework.response import Response
from rest_framework import status

from ...models import Person
from ..serializers import PersonCreateSerializer


class PersonCreateAPIView(APIView):

    def post(self, request: Request, /):

        serializer = PersonCreateSerializer(data=request.data)

        if not serializer.is_valid():
            return Response(
                serializer.errors,
                status.HTTP_422_UNPROCESSABLE_ENTITY,
            )

        # tafavove serializer.data ba serializer.validated_data chie?

        Person.objects.create(
            name=serializer.validated_data['name'],
            age=serializer.validated_data['age'], #chkar konim hatman adad bashe?
            email=serializer.validated_data['email'],
        )
        return Response(
            serializer.validated_data,
            status.HTTP_200_OK,
        )

# Moshkel 404 API?
# none?
# conten type agar none?