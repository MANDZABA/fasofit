from rest_framework import serializers
from .models import Livraison

class LivraisonSerializer(serializers.ModelSerializer):
    # Informations cruciales de la commande dont le livreur a besoin pour sa course
    adresse_livraison = serializers.CharField(source='commande.adresse_livraison', read_only=True)
    mode_livraison = serializers.CharField(source='commande.mode_livraison', read_only=True)
    nom_client = serializers.CharField(source='commande.client.get_full_name', read_only=True)
    telephone_client = serializers.CharField(source='commande.client.phone_number', read_only=True)
    nom_atelier = serializers.CharField(source='commande.atelier.nom_atelier', read_only=True)
    ville_atelier = serializers.CharField(source='commande.atelier.ville', read_only=True)
    
    reference_commande = serializers.SerializerMethodField()

    class Meta:
        model = Livraison
        fields = [
            'id',
            'commande',
            'reference_commande',
            'statut',
            'creneau_horaire',
            'photo_preuve',
            'gains_livreur',
            'nom_client',
            'telephone_client',
            'adresse_livraison',
            'mode_livraison',
            'nom_atelier',
            'ville_atelier'
        ]
        # Le livreur ne peut pas modifier ses gains ni changer la commande associée
        read_only_fields = ['commande', 'gains_livreur']

    def get_reference_commande(self, obj):
        return f"CMD-{str(obj.commande.id).zfill(4)}"