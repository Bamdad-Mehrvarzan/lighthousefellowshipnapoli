from django.contrib import admin

from ..models import Person


@admin.register(Person)
class PersonAdmin(admin.ModelAdmin):

    readonly_fields = ('created_at','updated_at', 'uuid')
