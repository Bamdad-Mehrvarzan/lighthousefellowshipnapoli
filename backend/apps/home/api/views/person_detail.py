from uuid import UUID

from rest_framework.views import APIView
from rest_framework.request import Request
from rest_framework.response import Response
from rest_framework import status

from ...models import Person
from ..serializers import PersonDetailSerializer


class PersonDetailAPIView(APIView):

    def get(self, request: Request, /, *, uuid: UUID):

        try:
            person = Person.objects.get(uuid=uuid)
        except Person.DoesNotExist:
            return Response(
                None,
                status.HTTP_404_NOT_FOUND,
            )

        serializer = PersonDetailSerializer(instance=person)

        return Response(
            serializer.data,
            status.HTTP_200_OK,
        )

# Moshkel 404 API?
# none?
# conten type agar none?