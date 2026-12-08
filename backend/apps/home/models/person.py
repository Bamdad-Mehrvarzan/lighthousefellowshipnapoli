from django.db import models
from django.utils.translation import gettext_lazy as _

from core.models import BaseModel


class Person(BaseModel):

	class PersonChoice(models.TextChoices):
		MALE = 'male', _('Male')
		FEMALE = 'female', _('Female')


	name = models.CharField(
		max_length=150,
    )
	age = models.PositiveSmallIntegerField()
	email = models.EmailField()
	image = models.ImageField( # max_length, upload to?
		null=True, # blank true mikhad?
		blank=True,
		#upload_to=''
	)
	gender = models.CharField(max_length=20, choices=PersonChoice, blank=True)

	def __str__(self):
		return self.name


	# class Meta :
	# 	ordering = ('-created_at',)