from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import LivraisonLivreurViewSet

router = DefaultRouter()
router.register(r'mes-courses', LivraisonLivreurViewSet, basename='livraison-livreur')

urlpatterns = [
    path('', include(router.urls)),
]