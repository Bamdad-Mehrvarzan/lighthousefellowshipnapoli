"""
URL configuration for Bamdad project.

The `urlpatterns` list routes URLs to views. For more information please see:
    https://docs.djangoproject.com/en/6.1/topics/http/urls/
Examples:
Function views
    1. Add an import:  from my_app import views
    2. Add a URL to urlpatterns:  path('', views.home, name='home')
Class-based views
    1. Add an import:  from other_app.views import Home
    2. Add a URL to urlpatterns:  path('', Home.as_view(), name='home')
Including another URLconf
    1. Import the include() function: from django.urls import include, path
    2. Add a URL to urlpatterns:  path('blog/', include('blog.urls'))
"""
from django.conf import settings
from django.conf.urls.i18n import i18n_patterns
from django.contrib import admin
from django.urls import include, path


urlpatterns = [
    # Non-localized URLs that bypass i18n routing (e.g., sitemap.xml, robots.txt, health checks).
] + i18n_patterns(
    # Localized URLs prefixed with a language code.
    # API_URLCONF resolves to the environment-specific API URLconf (dev, or prod).
    path('api/', include((settings.API_URLCONF, 'api'), 'api')),
    prefix_default_language=True,
) + [
    # Admin panel (non-localized, evaluated last).
    path(f'{settings.DJANGO_ADMIN_SECRET_PATH}/', admin.site.urls),
]
