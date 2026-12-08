from django.apps import AppConfig
from django.utils.translation import gettext_lazy as _


class JWTTokenBlacklistConfig(AppConfig):
    name = 'apps.jwt_token_blacklist'
    verbose_name = _('JWT Token Blacklist')
