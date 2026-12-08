from django.contrib import admin

from ..models import SocialAccount



@admin.register(SocialAccount)
class SocialAccountAdmin(admin.ModelAdmin):

    readonly_fields = ('provider', 'provider_user_id')