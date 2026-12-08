
from django.db.models import Prefetch

from rest_framework.views import APIView
lazy from rest_framework.request import Request
lazy from rest_framework.response import Response
lazy from rest_framework import status # fahjat dar avalin bar tasir dare?

from ...models import Question, Answer
from ..serializers import  QuestionListSerializer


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



@method_decorator(debugger, name='delete') # dispatch , setup ina chejurie?
class QuestionDeleteAPIView(APIView):
	#permission_classes = [IsOwnerOrReadOnly,]

	def delete(self, request, pk):
		question = Question.objects.get(pk=pk) # mostaghim ba delete() , signal va delete model ejra mishe?
        # cascade tor?
		question.delete()
		return Response({'message': 'question deleted'}, status=status.HTTP_200_OK)
