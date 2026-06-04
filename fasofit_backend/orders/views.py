from rest_framework import viewsets, status, mixins
from rest_framework.decorators import action
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from rest_framework.exceptions import PermissionDenied
from .models import Commande, FicheTechnique
from .serializers import CommandeSerializer
from mesures.models import ProfilMesure

class CommandeAtelierViewSet(mixins.ListModelMixin,
                             mixins.RetrieveModelMixin,
                             viewsets.GenericViewSet):
    #Espace Couturier / Designer.
    #Permet UNIQUEMENT de lister, voir les détails et modifier le statut de production.
    
    serializer_class = CommandeSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        user = self.request.user
        
        # Sécurité stricte : Seul un couturier avec un atelier actif accède aux données
        if user.role == 'couturier' and hasattr(user, 'atelier'):
            return Commande.objects.filter(atelier=user.atelier).order_by('-date_commande')
        
        return Commande.objects.none()

    @action(detail=True, methods=['patch'], url_path='update-status')
    def update_status(self, request, pk=None):
        # Ta logique initiale (très bonne) enrichie d'une sécurité sur le rôle
        if request.user.role != 'couturier':
            raise PermissionDenied("Seul le couturier de l'atelier peut modifier ce statut.")

        commande = self.get_object()
        nouveau_statut = request.data.get('status')

        statuts_valides = [choice[0] for choice in Commande.STATUT_PRODUCTION]

        if nouveau_statut in statuts_valides:
            commande.statut_production = nouveau_statut
            commande.save()
            
            # TODO: Déclencher une notification push au client ici (Module 3.2.4)
            
            return Response({
                "message": "Statut de production mis à jour avec succès !",
                "statut_actuel": commande.statut_production
            }, status=status.HTTP_200_OK)
            
        return Response({
            "error": f"Statut invalide. Choisissez parmi : {', '.join(statuts_valides)}"
        }, status=status.HTTP_400_BAD_REQUEST)
    
class CommandeClientViewSet(mixins.CreateModelMixin,
                            mixins.ListModelMixin,
                            mixins.RetrieveModelMixin,
                            viewsets.GenericViewSet):
    #API 3.2.3 : Espace Client.
    #Permet au client de passer commande et de suivre l'historique de ses achats.
    #Incorpore l'autocomplétion de la Fiche Technique.
    
    serializer_class = CommandeSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        # Un client ne voit QUE ses propres commandes passées
        if self.request.user.role == 'client':
            return Commande.objects.filter(client=self.request.user).order_by('-date_commande')
        return Commande.objects.none()

    def perform_create(self, serializer):
        # Sécurité : Seul un compte client peut commander
        if self.request.user.role != 'client':
            raise PermissionDenied("Seuls les clients peuvent passer commande.")

        # On récupère le profil de mesure sélectionné dans l'application Flutter
        profil_id = self.request.data.get('profil_mesure_id')
        if not profil_id:
            from rest_framework.exceptions import ValidationError
            raise ValidationError({"profil_mesure_id": "Vous devez sélectionner un profil de mesure pour cette commande."})

        try:
            profil = ProfilMesure.objects.get(id=profil_id, client=self.request.user)
        except ProfilMesure.DoesNotExist:
            from rest_framework.exceptions import ValidationError
            raise ValidationError({"profil_mesure_id": "Profil de mesure introuvable ou non autorisé."})

        # On sauvegarde la commande de base
        commande = serializer.save(client=self.request.user, statut_production='en_attente')

        # AUTOCOMPLÉTION & SNAPSHOT DE LA FICHE TECHNIQUE
        FicheTechnique.objects.create(
            commande=commande,
            tour_cou=profil.tour_cou,
            largeur_epaules=profil.largeur_epaules,
            tour_poitrine=profil.tour_poitrine,
            tour_taille=profil.tour_taille,
            tour_hanches=profil.tour_hanches,
            longueur_bras=profil.longueur_bras,
            longueur_totale=profil.longueur_totale
        )