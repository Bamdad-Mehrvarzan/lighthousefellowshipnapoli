from django.contrib import admin

from ..models import Question


@admin.register(Question)
class QuestionAdmin(admin.ModelAdmin):

    readonly_fields = ('updated_at', 'uuid')

    # def get_readonly_fields(self, request, obj=None):
    #     """
    #     Hook for specifying custom readonly fields.
    #     """
    #     return () if obj else self.readonly_fields
