from django.urls import path

from . import views

# app_name = 'accounts'

# Ordering can be important

# Tamame arguman haye path , ham dar inja , va ham dar urls.py asli baresi shavad

urlpatterns = (

    path('', views.HomeView.as_view(), name='home_mpa'),
)
