from django.urls import path, include


urlpatterns = [
    path('home/', include(('apps.home.api.urls', 'home'), 'home')),
    path('accounts/', include(('apps.accounts.api.urls', 'accounts'), 'accounts')),
]
