from django.contrib import admin
from .models import PointDeMesure

@admin.register(PointDeMesure)
class PointDeMesureAdmin(admin.ModelAdmin):
    # Les colonnes visibles dans la liste
    list_display = ['nom_point', 'ville', 'adresse_precise', 'latitude', 'longitude', 'taux_commission']
    # Barre de recherche dynamique
    search_fields = ['nom_point', 'ville', 'adresse_precise']
    # Filtre latéral
    list_filter = ['ville']