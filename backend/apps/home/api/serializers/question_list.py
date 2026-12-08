from django.contrib.auth import get_user_model
from rest_framework import serializers

from ...models import Question, Answer
from .answer_list import AnswerListSerializer


User = get_user_model()


class QuestionListSerializer(serializers.ModelSerializer):


    class UserSerializer(serializers.ModelSerializer):

        class Meta:
            model = User
            fields = ('uuid', 'email', 'first_name', 'last_name')
            read_only_fields = ('uuid', 'email', 'first_name', 'last_name')


    class AnswerSerializer(serializers.ModelSerializer):

        class UserSerializer(serializers.ModelSerializer):

            class Meta:
                model = User
                fields = ('uuid', 'email', 'first_name', 'last_name')
                read_only_fields = ('uuid', 'email', 'first_name', 'last_name')

        user = UserSerializer(read_only=True)

        class Meta:
            model = Answer
            fields = ('uuid', 'created_at', 'updated_at', 'body', 'user')
            read_only_fields = ('uuid', 'created_at', 'updated_at', 'body', 'user')

    user = UserSerializer(read_only=True)
    answers = AnswerSerializer(read_only=True, many=True)

    class Meta:

        model = Question
        fields = ('uuid', 'created_at', 'updated_at', 'user', 'title', 'slug', 'body', 'answers')
        



    # field mohasebati karbordi -> serializers.SerializerMethodField()
    # in dastane read_only mohene , document check beshe ke niaz has aslan ya na baraye nested?

 # explciti neveshtam behtare
 #read_only_fields = ('updated_at', 'user', 'title', 'slug', 'body', 'answers')
