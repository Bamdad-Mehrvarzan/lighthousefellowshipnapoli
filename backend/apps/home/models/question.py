from django.db import models
from django.conf import settings

from core.models import BaseModel


class Question(BaseModel):

	user = models.ForeignKey(
		to=settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='questions',
    )
	title = models.CharField(
		max_length=200,
    )
	slug = models.SlugField(
		max_length=200,
        unique=True,
    )
	body = models.TextField()
	status = models.BooleanField(
		default=True,
	)

	def __str__(self):
		return f'{self.user} - {self.title[:20]}'
