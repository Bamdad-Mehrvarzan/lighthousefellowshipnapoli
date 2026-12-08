from rest_framework import serializers

from ...models import Answer


class AnswerListSerializer(serializers.ModelSerializer):

    class Meta:

        model = Answer
        fields = ('uuid', 'created_at', 'updated_at', 'user', 'question', 'body')
        # explciti neveshtam behtare