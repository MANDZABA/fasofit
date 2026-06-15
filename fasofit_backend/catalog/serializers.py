from rest_framework import serializers
from .models import ModeleCatalogue, ImageModele

class ImageModeleSerializer(serializers.ModelSerializer):
    class Meta:
        model = ImageModele
        fields = ['id', 'image']

class ModeleCatalogueSerializer(serializers.ModelSerializer):
    images = ImageModeleSerializer(many=True, read_only=True)
    atelier_nom = serializers.CharField(source='atelier.nom_atelier', read_only=True)
    atelier_ville = serializers.CharField(source='atelier.ville', read_only=True)
    
    # Permet à Flutter de savoir si le client connecté a mis ce vêtement en favori
    is_favori = serializers.SerializerMethodField()
    favoris_count = serializers.IntegerField(source='favoris.count', read_only=True)

    class Meta:
        model = ModeleCatalogue
        fields = [
            'id', 
            'atelier', 
            'atelier_nom', 
            'atelier_ville', 
            'titre', 
            'description', 
            'categorie', 
            'genre',
            'prix_de_base', 
            'delai_execution_jours', 
            'est_tendance', 
            'images', 
            'is_favori', 
            'favoris_count'
        ]
        # 'atelier' est rempli automatiquement dans la vue lors de la création
        read_only_fields = ['atelier', 'est_tendance']

    def get_is_favori(self, obj):
        user = self.context.get('request').user
        if user and user.is_authenticated:
            return obj.favoris.filter(id=user.id).exists()
        return False