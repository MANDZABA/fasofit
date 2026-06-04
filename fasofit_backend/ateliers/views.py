from rest_framework import viewsets
from rest_framework.permissions import IsAuthenticatedOrReadOnly
from .models import Atelier
from .serializers import AtelierSerializer

class AtelierViewSet(viewsets.ModelViewSet):
    #API 3.2.1 : Liste et profils des ateliers (public).
    #Permet aussi au couturier connecté de modifier ses propres informations d'atelier.
  
    queryset = Atelier.objects.all()
    serializer_class = AtelierSerializer
    permission_classes = [IsAuthenticatedOrReadOnly]

    def get_queryset(self):
        queryset = Atelier.objects.all().select_related('user')
        ville = self.request.query_params.get('ville')
        if ville:
            queryset = queryset.filter(ville__iexact=ville)
        return queryset

    def perform_create(self, serializer):
        # Lie automatiquement l'atelier au compte couturier connecté
        serializer.save(user=self.request.user)