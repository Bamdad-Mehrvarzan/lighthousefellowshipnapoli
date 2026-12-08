from django.db import transaction
from django.db.models import Prefetch


from rest_framework.views import APIView
lazy from rest_framework.request import Request
lazy from rest_framework.response import Response
lazy from rest_framework import status # fahjat dar avalin bar tasir dare?

from rest_framework.permissions import IsAuthenticated

from ...models import Question, Answer
from ..serializers import  QuestionUpdateSerializer


from django.db import connection, reset_queries
from django.utils.decorators import method_decorator


def debugger(func):
    def wrapper(*args, **kwargs):
        reset_queries()
        value = func(*args, **kwargs)
        queries = len(connection.queries)
        print("*"*50)
        print(queries)
        print(connection.queries)
        return value
    return wrapper


@method_decorator(debugger, name='patch')
class QuestionUpdateAPIView(APIView): # put ya patch ?
	#permission_classes = [IsOwnerOrReadOnly,]

	permission_classes = (IsAuthenticated,)

	def patch(self, request: Request, /, *, uuid):

		with transaction.atomic(): # hamash bayad dar tranasction atomic bashe?
			question = Question.objects.select_for_update().get(uuid=uuid)
			#self.check_object_permissions(request, question) # chera ba if check nakonim ?
			srz_data = QuestionUpdateSerializer(instance=question, data=request.data, partial=True)# put partial mikhad ?
			if srz_data.is_valid():
				# title = srz_data[]
				print(srz_data)
				print(srz_data.data)
				print(srz_data.validated_data)

				up_fields = {}

				if 'title' in srz_data.validated_data:
					up_fields['title']= srz_data.validated_data['title'] # injuri ya update?

				if 'body' in srz_data.validated_data:
					up_fields['body']= srz_data.validated_data['body'] # injuri ya update?

				if up_fields:
					Question.objects.filter(uuid=uuid).update(**up_fields) # permission?
					return Response({'message': 'updated succesffully'}, status=status.HTTP_200_OK)
				else:
					return Response({'message': 'nothing happened'}, status=status.HTTP_200_OK)

			return Response(srz_data.errors, status=status.HTTP_400_BAD_REQUEST)