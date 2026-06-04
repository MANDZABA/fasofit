from rest_framework import serializers
from .models import Atelier

class AtelierSerializer(serializers.ModelSerializer):
    couturier_nom = serializers.CharField(source='user.get_full_name', read_only=True)
    couturier_telephone = serializers.CharField(source='user.phone_number', read_only=True)

    class Meta:
        model = Atelier
        fields = [
            'id', 
            'nom_atelier', 
            'description', 
            'ville', 
            'disponibilite_planning', 
            'couturier_nom', 
            'couturier_telephone'
        ]