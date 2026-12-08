from django.contrib import admin

from ..models import Answer


@admin.register(Answer)
class AnswerAdmin(admin.ModelAdmin):

    readonly_fields = ('updated_at', 'uuid')

    # def get_readonly_fields(self, request, obj=None):
    #     """
    #     Hook for specifying custom readonly fields.
    #     """
    #     return () if obj else self.readonly_fields