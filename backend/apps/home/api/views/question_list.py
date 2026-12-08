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



@method_decorator(debugger, name='get') # dispatch , setup ina chejurie?
class QuestionListAPIView(APIView):  # didane query ha
	#throttle_scope = 'questions'
	

    # anser ha?
	# user_id or username or uuid ? dar jwt chi bashe?
	# Pagination

	# permission_classes = (AllowAny,)


	# nokte besiar mohem
	# 0. khandae data hatman ModelSerializer + read_only
	# 1. filed hayi ke gharar hast bargarde dar serializer moskahas beshe
	# 2. tebghe an query behine beshe

    def get(self, request: Request, /):
  

        print(request.user)
        print(bool(request.user))

		# questions = Question.objects.select_related('user').prefetch_related(
		# 		Prefetch(
		# 			'answers',
		# 			queryset=Answer.objects.select_related('user')
		# 		)
		# 	)
		
		# # order_by mikhad
		# srz_data = QuestionListSerializer(instance=questions, many=True).data   # arguman hash baresi beshe   / khodesh chie ? bedoone data
        #return Response(srz_data, status=status.HTTP_200_OK)

        questions = Question.objects.select_related(
            'user',
            ).only(
            'uuid',
            'created_at',
            'updated_at',
            'user__uuid',
            'user__email',
            'user__first_name',
            'user__last_name',
            'title',
            'slug',
            'body',
        ).prefetch_related(Prefetch('answers', queryset=Answer.objects.select_related('user').only(
            'uuid',
            'created_at',
            'updated_at',
            'body',
            'user__uuid',
            'user__email',
            'user__first_name',
            'user__last_name',
            'question'
            )))
         # question_id # question__id ? dar select_related bayad bashe ya na ?
        # ham birooni va ham darooni order_by mikhad ?

        serializer = QuestionListSerializer(instance=questions, many=True)

        return Response(
            serializer.data, # dict nist ke ! - moshekel taghir name column ha ?
            status.HTTP_200_OK,
        )
