from django.urls import path
from .views import (
    ProfileView,
    RequestOTPView,
    VerifyOTPView,
    RegisterView,   
    LoginView,      
)
urlpatterns = [
    path('register/', RegisterView.as_view(), name='register'),
    path('login/', LoginView.as_view(), name='login'),
    path('request-otp/', RequestOTPView.as_view(), name='request_otp'),
    path('verify-otp/', VerifyOTPView.as_view(), name='verify_otp'),
    path('profile/', ProfileView.as_view(), name='user-profile'),
]