from django.urls import path

from . import views

urlpatterns = (
    path('home/', views.ChurchHomeAPIView.as_view(), name='home'),
    path('info/', views.ChurchInfoAPIView.as_view(), name='info'),
    path('events/', views.EventListAPIView.as_view(), name='event_list'),
    path('events/<uuid:uuid>/', views.EventDetailAPIView.as_view(), name='event_detail'),
    path('sermons/', views.SermonListAPIView.as_view(), name='sermon_list'),
    path('sermons/<uuid:uuid>/', views.SermonDetailAPIView.as_view(), name='sermon_detail'),
    path('sermon-notes/', views.SermonNoteListAPIView.as_view(), name='sermon_note_list'),
    path('sermon-notes/<uuid:uuid>/', views.SermonNoteDetailAPIView.as_view(), name='sermon_note_detail'),
    path('devotionals/', views.DevotionalListAPIView.as_view(), name='devotional_list'),
    path('devotionals/today/', views.DevotionalTodayAPIView.as_view(), name='devotional_today'),
    path('devotionals/<uuid:uuid>/', views.DevotionalDetailAPIView.as_view(), name='devotional_detail'),
    path('prayer-requests/', views.PrayerRequestCreateAPIView.as_view(), name='prayer_request_create'),
)
