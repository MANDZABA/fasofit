from django.contrib import admin
from .models import ModeleCatalogue, ImageModele

class ImageModeleInline(admin.TabularInline):
    model = ImageModele
    extra = 3 # Permet d'uploader 3 images d'un coup depuis le même formulaire

@admin.register(ModeleCatalogue)
class ModeleCatalogueAdmin(admin.ModelAdmin):
    list_display = ['titre', 'atelier', 'categorie', 'prix_de_base', 'est_tendance']
    list_filter = ['categorie', 'est_tendance', 'atelier__ville']
    search_fields = ['titre', 'description']
    inlines = [ImageModeleInline]