from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import PointDeMesureViewSet

router = DefaultRouter()
router.register(r'centres', PointDeMesureViewSet, basename='centres-mesure')

urlpatterns = [
    path('', include(router.urls)),
]