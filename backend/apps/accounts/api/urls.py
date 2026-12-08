from django.urls import path

from . import views

# Ordering can be important

# Tamame arguman haye path , ham dar inja , va ham dar urls.py asli baresi shavad

urlpatterns = (

    path('register/', views.UserRegisterAPIView.as_view(), name='register'), # esme inam az package haye amade biad
    #path('home/', views.HomeAPIView.as_view(), name='home'), # in dar API karbord dare?

    path('token/', views.TokenObtainPairAPIView.as_view(), name='token_obtain_pair'), # Thrtootle lazem darad az web server vali - default ash baresi beshe
    path('login/google/', views.GoogleLoginAPIView.as_view(), name='login_google'),
    path('login/apple/', views.AppleLoginAPIView.as_view(), name='login_apple'),
    path('password_change/', views.PasswordChangeAPIView.as_view(), name='password_change'),
    #path('token/refresh/', views.TokenRefreshAPIView.as_view(), name='token_refresh'),
    #path('token/verify/', views.TokenVerifyAPIView.as_view(), name='token_verify'),

    # tafavote logout=samte front-end vs revoke kardan = Batel kardane samte server ?
    # endpoint ba logout ba che methodi bayad bashe? (delete?) (permission lazem ham mikhaym)
    # status code = 204 mikhad ? ba{} ya ba None?
    # jelogiri az namayeshe mohtavaye HTML , aks dar EMAIL
    # Amniat dore baraye MONGARD
    # Logout kardan az hame ja (dar jwt), yani hameye token haye karbar bayad pak beshe(Agar tikesho zad)
    # az package hayi ke vujud dare , negah beshe va elham gerefte beshe

    # هیچوقت مفهوم رفرش توکن نفهمیدم. اگر قراره رفرش توکن مجوز ورود بده برای مثلا یک هفته. خب چه کاریه همون اکسس توکن رو‌ برای یک هفته ست میکنیم. مشکل این حرف چیه؟
    

    


    # password taghir kone bayad token ha batel beshan
    # ya kolan invalidate kardaneshan chejurie ba yek API ? (logout from all accounts)
    # CSRF chi mishe? baraye mobile va web fargh mikone? csrf exempt
    # aslan csrf dar django mamooli chejuri kar mikone ? dar homepage check konam , vs CSRF middleware
    # batel shodane csrf token va seesion id dar django sonati
    # contrib.auth.sites chie ?
    # SITE_id CHIE?
    # SABTE NAM BA SOCIAL , LOGIN BA SOCIAL
)
