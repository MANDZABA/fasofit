from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticatedOrReadOnly, IsAuthenticated
from django.db.models import Q
from .models import ModeleCatalogue
from .serializers import ModeleCatalogueSerializer

class CataloguePublicViewSet(viewsets.ReadOnlyModelViewSet):
    """
    API 3.2.1 : Découverte & Recherche globale pour les clients.
    Accessible en lecture seule sans connexion, mais nécessite d'être connecté pour les favoris.
    """
    serializer_class = ModeleCatalogueSerializer
    permission_classes = [IsAuthenticatedOrReadOnly]

    def get_queryset(self):
        # Utilisation de select_related/prefetch_related pour optimiser les requêtes SQL (évite le problème N+1)
        queryset = ModeleCatalogue.objects.all().prefetch_related('images').select_related('atelier__user')
        
        # Récupération des filtres avancés depuis les query parameters (ex: ?categorie=pagne&ville=Ouagadougou)
        categorie = self.request.query_params.get('categorie')
        prix_max = self.request.query_params.get('prix_max')
        delai_max = self.request.query_params.get('delai_max')
        ville = self.request.query_params.get('ville')
        search = self.request.query_params.get('search')
        tendance = self.request.query_params.get('tendance')

        if categorie:
            queryset = queryset.filter(categorie=categorie)
        if prix_max:
            queryset = queryset.filter(prix_de_base__lte=prix_max)
        if delai_max:
            queryset = queryset.filter(delai_execution_jours__lte=delai_max)
        if ville:
            queryset = queryset.filter(atelier__ville__iexact=ville)
        if tendance == 'true':
            queryset = queryset.filter(est_tendance=True)
        if search:
            # Recherche textuelle globale : cherche dans le titre, la description (style, tissu...)
            queryset = queryset.filter(Q(titre__icontains=search) | Q(description__icontains=search))
            
        return queryset

    @action(detail=True, methods=['post'], permission_classes=[IsAuthenticated])
    def toggle_favori(self, request, pk=None):
        """Action pour ajouter/retirer un modèle de sa liste de souhaits."""
        modele = self.get_object()
        user = request.user
        
        if modele.favoris.filter(id=user.id).exists():
            modele.favoris.remove(user)
            return Response({"is_favori": False, "message": "Retiré des favoris"}, status=status.HTTP_200_OK)
        else:
            modele.favoris.add(user)
            return Response({"is_favori": True, "message": "Ajouté aux favoris"}, status=status.HTTP_200_OK)


class CatalogueAtelierViewSet(viewsets.ModelViewSet):
    """
    API 3.2.5 : Espace Couturier / Designer pour gérer son catalogue personnel.
    """
    serializer_class = ModeleCatalogueSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        user = self.request.user
        if hasattr(user, 'atelier'):
            return ModeleCatalogue.objects.filter(atelier=user.atelier).prefetch_related('images')
        return ModeleCatalogue.objects.none()

    def perform_create(self, serializer):
        # Attache automatiquement la création à l'atelier du couturier connecté
        serializer.save(atelier=self.request.user.atelier)