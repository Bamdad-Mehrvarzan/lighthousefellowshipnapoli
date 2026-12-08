from rest_framework import serializers

from ...models import Question


class QuestionUpdateSerializer(serializers.ModelSerializer):
	
	class Meta:
		model = Question
		fields = ('title', 'body') # partial inja?