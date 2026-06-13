from django.urls import path
from .views import ProfileView, RequestOTPView, VerifyOTPView

urlpatterns = [
    path('request-otp/', RequestOTPView.as_view(), name='request_otp'),
    path('verify-otp/', VerifyOTPView.as_view(), name='verify_otp'),
    path('profile/', ProfileView.as_view(), name='user-profile'),
]