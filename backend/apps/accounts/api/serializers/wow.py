from rest_framework import serializers
from apps.home.models import Question, Answer
from django.contrib.auth import get_user_model
# from .custom_relational_fields import UserEmailNameRelationalField

User = get_user_model()

# context

class QuestionSerializer(serializers.ModelSerializer):
	# in read_only kheyli moheme

	# user = UserEmailNameRelationalField(read_only=True) # customm relational field
	#user = serializers.StringRelatedField(read_only=True) # kheyli moheme
	#user = serializers.PrimaryKeyRelatedField(read_only=True) # default hamie
	# HyperLink
	#user = serializers.SlugRelatedField(read_only=True, field_name='title') # baraye nameshe field delkhah

	

	class UserSerializer(serializers.ModelSerializer):

		class Meta:
			model = User
			fields = ('uuid', 'email', 'first_name', 'last_name')


	class AnswerSerializer(serializers.ModelSerializer):

		class UserSerializer(serializers.ModelSerializer):

			class Meta:
				model = User
				fields = ('uuid', 'email', 'first_name', 'last_name')

		user = UserSerializer(read_only=True)

		class Meta:
			model = Answer
			fields = ('uuid', 'created_at', 'updated_at', 'body', 'user')
		

	user = UserSerializer(read_only=True)
	answers = AnswerSerializer(read_only=True, many=True)

	class Meta:
		model = Question
		fields = ('uuid', 'created_at', 'updated_at', 'title', 'slug', 'body', 'user', 'answers')





class AnswerSerializer(serializers.ModelSerializer):
	class Meta:
		model = Answer
		fields = '__all__'
