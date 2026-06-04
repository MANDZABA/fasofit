from rest_framework import serializers
from .models import PointDeMesure

class PointDeMesureSerializer(serializers.ModelSerializer):
    # Infos de contact de base récupérées depuis le compte User lié
    contact_phone = serializers.CharField(source='user.phone_number', read_only=True)
    contact_email = serializers.CharField(source='user.email', read_only=True)

    class Meta:
        model = PointDeMesure
        fields = [
            'id', 
            'nom_point', 
            'adresse_precise', 
            'ville', 
            'latitude', 
            'longitude', 
            'contact_phone',
            'contact_email'
        ]