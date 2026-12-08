from django.urls import path, include

from . import views

# app_name = 'accounts'

# Ordering can be important

# Tamame arguman haye path , ham dar inja , va ham dar urls.py asli baresi shavad

urlpatterns = (
    path('mpa/', include('apps.home.urls')),
    
    path('', views.HomeAPIView.as_view(), name='home'),
    path('persons/', views.PersonListAPIView.as_view(), name='person_list'),
    path('persons/ms/', views.PersonListMSAPIView.as_view(), name='person_list'),
    path('persons/val/', views.PersonListValAPIView.as_view(), name='person_list'),
    path('persons/create/', views.PersonCreateAPIView.as_view(), name='person_create'),
    path('persons/<uuid:uuid>/', views.PersonDetailAPIView.as_view(), name='person_detail'),

    path('questions/', views.QuestionListAPIView.as_view(), name='question_list'),
    path('questions/create/', views.QuestionListAPIView.as_view(), name='question_create'),
    path('questions/update/<uuid:uuid>/', views.QuestionUpdateAPIView.as_view(), name='question_update'),
    path('questions/delete/<uuid:uuid>/', views.QuestionDeleteAPIView.as_view(), name='question_delete'),

    path('questions/generics/', views.QuestionGenericListAPIView.as_view(), name='question_generic_list'),
)
