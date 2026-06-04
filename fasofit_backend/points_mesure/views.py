from rest_framework import viewsets
from rest_framework.permissions import IsAuthenticatedOrReadOnly
from .models import PointDeMesure
from .serializers import PointDeMesureSerializer

class PointDeMesureViewSet(viewsets.ReadOnlyModelViewSet):
    """
    API 3.2.6 : Liste et détails des Points de Mesure agréés.
    Ouvert en lecture seule à tout le monde (pour afficher sur la carte Flutter).
    """
    serializer_class = PointDeMesureSerializer
    permission_classes = [IsAuthenticatedOrReadOnly]

    def get_queryset(self):
        queryset = PointDeMesure.objects.all().select_related('user')
        # Filtre optionnel par ville (ex: ?ville=Ouagadougou)
        ville = self.request.query_params.get('ville')
        if ville:
            queryset = queryset.filter(ville__iexact=ville)
        return queryset