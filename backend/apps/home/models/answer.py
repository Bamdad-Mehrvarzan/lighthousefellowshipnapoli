from django.db import models
from django.conf import settings

from core.models import BaseModel
from .question import Question


class Answer(BaseModel):

	user = models.ForeignKey(
		to=settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='answers'
    )
	question = models.ForeignKey(
		to=Question,
        on_delete=models.CASCADE,
		related_name='answers',
	)
	body = models.TextField()

	def __str__(self):
		return f'{self.user} - {self.question.title[:20]}'
