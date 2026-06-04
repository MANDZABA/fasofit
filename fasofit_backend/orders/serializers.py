from rest_framework import serializers
from .models import Commande, FicheTechnique, Evaluation

class FicheTechniqueSerializer(serializers.ModelSerializer):
    class Meta:
        model = FicheTechnique
        fields = ['mesures_integrees', 'notes_couturier']

class CommandeSerializer(serializers.ModelSerializer):
    # On ajoute des champs calculés ou lisibles pour l'application Flutter
    client_name = serializers.CharField(source='client.get_full_name', read_only=True)
    client_phone = serializers.CharField(source='client.phone_number', read_only=True)
    modele_titre = serializers.CharField(source='modele.titre', default="Modèle personnalisé", read_only=True)
    fiche_technique = FicheTechniqueSerializer(read_only=True)

    # Correspondance avec l'affichage de l'application mobile (ex: CMD #0012)
    reference = serializers.SerializerMethodField()

    class Meta:
        model = Commande
        fields = [
            'id', 
            'reference',
            'client_name', 
            'client_phone', 
            'modele_titre', 
            'tissu_fourni_par_client', 
            'details_customisation', 
            'prix_total', 
            'est_payee', 
            'mode_paiement', 
            'statut_production', 
            'mode_livraison', 
            'adresse_livraison', 
            'date_commande', 
            'date_livraison_prevue',
            'fiche_technique'
        ]

    def get_reference(self, obj):
        # Génère une jolie référence lisible comme "CMD-0042"
        return f"CMD-{str(obj.id).zfill(4)}"