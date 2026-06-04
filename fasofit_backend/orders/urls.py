from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import CommandeAtelierViewSet, CommandeClientViewSet

router = DefaultRouter()
# Route pour le tableau de bord du Couturier
router.register(r'ateliers', CommandeAtelierViewSet, basename='commande-atelier')
# Route pour le panier et les commandes du Client
router.register(r'mes-commandes', CommandeClientViewSet, basename='commande-client')

urlpatterns = [
    path('', include(router.urls)),
]