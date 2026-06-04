from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from rest_framework.parsers import MultiPartParser, FormParser
from .models import Livraison
from .serializers import LivraisonSerializer

class LivraisonLivreurViewSet(viewsets.ModelViewSet):
    #API 3.2.7 : Espace personnel du livreur connecté.
    #Lui permet de suivre son planning de livraison et de valider ses courses.
    
    serializer_class = LivraisonSerializer
    permission_classes = [IsAuthenticated]
    # Nécessaire pour pouvoir uploader des fichiers (Photos preuves) depuis Flutter
    parser_classes = [MultiPartParser, FormParser]

    def get_queryset(self):
        user = self.request.user
        # Sécurité : Le livreur ne voit que les courses qui lui ont été personnellement attribuées
        if user.role == 'livreur':
            return Livraison.objects.filter(livreur=user).select_related('commande__client', 'commande__atelier')
        return Livraison.objects.none()

    @action(detail=True, methods=['patch'], url_path='valider-livraison')
    def valider_livraison(self, request, pk=None):
        #Endpoint permettant au livreur de clôturer sa course en y joignant la photo preuve.
        #Exemple : PATCH /api/delivery/mes-courses/<id>/valider-livraison/
        
        livraison = self.get_object()
        photo = request.FILES.get('photo_preuve')

        if not photo:
            return Response(
                {"error": "Une photo de preuve est obligatoire pour valider la livraison."}, 
                status=status.HTTP_400_BAD_REQUEST
            )

        livraison.photo_preuve = photo
        livraison.statut = 'livre'
        livraison.save()

        # On met automatiquement à jour le statut de la commande parente
        commande = livraison.commande
        commande.statut_production = 'livre'
        commande.save()

        return Response({
            "message": "Course validée avec succès ! Statut mis à jour.",
            "statut_livraison": livraison.statut,
            "statut_commande": commande.statut_production
        }, status=status.HTTP_200_OK)