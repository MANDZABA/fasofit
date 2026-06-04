from rest_framework import serializers
from .models import ProfilMesure, RendezVousMesure

class ProfilMesureSerializer(serializers.ModelSerializer):
    class Meta:
        model = ProfilMesure
        fields = [
            'id', 
            'nom_profil', 
            'genre', 
            'tour_cou', 
            'largeur_epaules', 
            'tour_poitrine', 
            'tour_taille', 
            'tour_hanches', 
            'longueur_bras', 
            'longueur_totale', 
            'date_mise_a_jour'
        ]
        # Le client est extrait de la session (token), pas besoin de le passer dans le JSON
        read_only_fields = ['date_mise_a_jour']


class RendezVousMesureSerializer(serializers.ModelSerializer):
    # Infos complémentaires lues depuis l'application points_mesure pour faciliter l'affichage Flutter
    point_mesure_nom = serializers.CharField(source='point_mesure.nom_point', read_only=True)
    point_mesure_adresse = serializers.CharField(source='point_mesure.adresse_precise', read_only=True)
    client_name = serializers.CharField(source='client.get_full_name', read_only=True)
    client_phone = serializers.CharField(source='client.phone_number', read_only=True)

    class Meta:
        model = RendezVousMesure
        fields = [
            'id', 
            'point_mesure', 
            'point_mesure_nom', 
            'point_mesure_adresse',
            'client_name',
            'client_phone',
            'date_heure', 
            'statut'
        ]
        read_only_fields = ['statut']