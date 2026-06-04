from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import CataloguePublicViewSet, CatalogueAtelierViewSet

router = DefaultRouter()
# Route pour le feed et la recherche client
router.register(r'decouverte', CataloguePublicViewSet, basename='catalogue-public')
# Route pour la gestion du catalogue de l'atelier
router.register(r'mon-catalogue', CatalogueAtelierViewSet, basename='catalogue-atelier')

urlpatterns = [
    path('', include(router.urls)),
]