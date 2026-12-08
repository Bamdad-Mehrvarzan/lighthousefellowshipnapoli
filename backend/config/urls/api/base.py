from django.urls import path, include


urlpatterns = [
    path('accounts/', include(('apps.accounts.api.urls', 'accounts'), 'accounts')),
    path('church/', include(('apps.church.api.urls', 'church'), 'church')),
]
