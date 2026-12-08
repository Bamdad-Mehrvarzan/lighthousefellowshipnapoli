from datetime import datetime
from typing import TypeVar

from django.contrib import admin
from django.contrib.auth.models import AbstractBaseUser
from django.db.models import QuerySet
from django.utils.translation import gettext_lazy as _
from rest_framework_simplejwt.models import TokenUser

from ..models import BlacklistedToken

AuthUser = TypeVar("AuthUser", AbstractBaseUser, TokenUser)


admin.register(BlacklistedToken)
class BlacklistedTokenAdmin(admin.ModelAdmin):
    list_display = (
        "token_jti",
        "token_user",
        "token_created_at",
        "token_expires_at",
        "blacklisted_at",
    )
    search_fields = (
        "token__user__id",
        "token__jti",
    )
    ordering = ("token__user",)

    def get_queryset(self, *args, **kwargs) -> QuerySet:
        qs = super().get_queryset(*args, **kwargs)

        return qs.select_related("token__user")

    def token_jti(self, obj: BlacklistedToken) -> str:
        return obj.token.jti

    token_jti.short_description = _("jti")  # type: ignore
    token_jti.admin_order_field = "token__jti"  # type: ignore

    def token_user(self, obj: BlacklistedToken) -> AuthUser:
        return obj.token.user

    token_user.short_description = _("user")  # type: ignore
    token_user.admin_order_field = "token__user"  # type: ignore

    def token_created_at(self, obj: BlacklistedToken) -> datetime:
        return obj.token.created_at

    token_created_at.short_description = _("created at")  # type: ignore
    token_created_at.admin_order_field = "token__created_at"  # type: ignore

    def token_expires_at(self, obj: BlacklistedToken) -> datetime:
        return obj.token.expires_at

    token_expires_at.short_description = _("expires at")  # type: ignore
    token_expires_at.admin_order_field = "token__expires_at"  # type: ignore

