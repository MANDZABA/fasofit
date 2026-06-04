from django.shortcuts import render

# Create your views here.
from rest_framework import viewsets, status
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from django.db.models import Q
from .models import Message
from .serializers import MessageSerializer

class MessageViewSet(viewsets.ModelViewSet):
    #API 3.2.4 : Messagerie interne liée à une commande.
    
    serializer_class = MessageSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        # Récupère l'ID de la commande depuis les paramètres de l'URL (ex: ?commande=5)
        commande_id = self.request.query_params.get('commande')
        if commande_id:
            user = self.request.user
            # Sécurité stricte : l'utilisateur doit être soit le client de la commande, 
            # soit le propriétaire de l'atelier qui gère la commande.
            return Message.objects.filter(commande_id=commande_id).filter(
                Q(commande__client=user) | Q(commande__atelier__user=user)
            ).order_by('date_envoi')
            
        return Message.objects.none()

    def perform_create(self, serializer):
        # Enregistre le message en désignant l'utilisateur connecté comme expéditeur
        serializer.save(expediteur=self.request.user)