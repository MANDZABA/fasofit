from rest_framework import viewsets, status
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from .models import ProfilMesure, RendezVousMesure
from .serializers import ProfilMesureSerializer, RendezVousMesureSerializer

class ProfilMesureViewSet(viewsets.ModelViewSet):
    """
    API 3.2.2 : Gestion multi-profils de mesures (Moi, Enfant, Épouse...)
    Un client ne peut voir et modifier que ses propres profils.
    """
    serializer_class = ProfilMesureSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        # L'utilisateur connecté ne voit QUE ses profils de mesures
        return ProfilMesure.objects.filter(client=self.request.user)

    def perform_create(self, serializer):
        # Associe automatiquement le profil au client connecté
        serializer.save(client=self.request.user)


class RendezVousMesureViewSet(viewsets.ModelViewSet):
    
    #API Prise de RDV et suivi de l'agenda
    #S'adapte dynamiquement selon le rôle (Client ou Point de Mesure)
    
    serializer_class = RendezVousMesureSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        user = self.request.user
        
        # 1. Si c'est un client : il voit ses propres rendez-vous pris
        if user.role == 'client':
            return RendezVousMesure.objects.filter(client=user).order_by('date_heure')
            
        # 2. Si c'est un point de mesure : il voit les rendez-vous pris chez lui
        elif user.role == 'point_mesure' and hasattr(user, 'point_mesure'):
            return RendezVousMesure.objects.filter(point_mesure=user.point_mesure).order_by('date_heure')
            
        return RendezVousMesure.objects.none()

    def perform_create(self, serializer):
        # Sécurité : Seuls les clients prennent RDV depuis l'app
        if self.request.user.role == 'client':
            serializer.save(client=self.request.user)
        else:
            from rest_framework.exceptions import ValidationError
            raise ValidationError("Seuls les comptes clients peuvent planifier un rendez-vous.")