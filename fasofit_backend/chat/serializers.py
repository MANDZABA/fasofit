from rest_framework import serializers
from .models import Message

class MessageSerializer(serializers.ModelSerializer):
    sender_name = serializers.CharField(source='expediteur.get_full_name', read_only=True)
    # Permet à Flutter de savoir instantanément si le message vient de l'utilisateur connecté (bulle à droite ou à gauche)
    is_me = serializers.SerializerMethodField()

    class Meta:
        model = Message
        fields = ['id', 'commande', 'sender_name', 'texte', 'photo', 'date_envoi', 'is_me']
        read_only_fields = ['expediteur', 'date_envoi']

    def get_is_me(self, obj):
        user = self.context.get('request').user
        if user and user.is_authenticated:
            return obj.expediteur == user
        return False