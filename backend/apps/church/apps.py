from django.apps import AppConfig
from django.utils.translation import gettext_lazy as _


class ChurchConfig(AppConfig):
    name = 'apps.church'
    verbose_name = _('Lighthouse Fellowship Napoli')
