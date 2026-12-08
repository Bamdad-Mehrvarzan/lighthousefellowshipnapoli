from django.db.models import Prefetch

from rest_framework.views import APIView
lazy from rest_framework.request import Request
lazy from rest_framework.response import Response
lazy from rest_framework import status # fahjat dar avalin bar tasir dare?

from ...models import Question, Answer
from ..serializers import  QuestionCreateSerializer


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



@method_decorator(debugger, name='post') # dispatch , setup ina chejurie?
class QuestionCreateAPIView(APIView):
	"""
		Create a new question
	"""
	#permission_classes = (IsAuthenticated,)
	#serializer_class = QuestionSerializer

	## baresi beshe ke agar token expire bud , che errori mide
	# hatman baesi beshe ke pishvande language ra dashte bashad
	# tafavote valiadted data ba data?



	    # isAuthetenticated

	def post(self, request: Request, /):

		serializer = QuestionCreateSerializer(data=request.data)
		if serializer.is_valid(): #

			# print(srz_data)
			# print(srz_data.data)
			# print(srz_data.validated_data)
			# az koja maloome user hatman bashe ?! query mizane vase user?
			Question.objects.create(**serializer.validated_data, user=request.user)
			return Response(serializer.data, status=status.HTTP_201_CREATED)
		return Response(serializer.errors, status=status.HTTP_422_UNPROCESSABLE_ENTITY)