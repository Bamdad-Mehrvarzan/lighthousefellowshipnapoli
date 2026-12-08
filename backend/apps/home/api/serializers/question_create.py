from rest_framework import serializers

from ...models import Question


class QuestionCreateSerializer(serializers.ModelSerializer):
	
	class Meta:
		model = Question
		fields = ('title', 'slug', 'body')