from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import ProfilMesureViewSet, RendezVousMesureViewSet

router = DefaultRouter()
# Route pour gérer ses fiches de mensurations
router.register(r'profils', ProfilMesureViewSet, basename='profil-mesure')
# Route pour la prise et consultation des rendez-vous
router.register(r'rendezvous', RendezVousMesureViewSet, basename='rdv-mesure')

urlpatterns = [
    path('', include(router.urls)),
]