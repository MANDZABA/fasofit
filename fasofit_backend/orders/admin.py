# orders/admin.py
from django.contrib import admin
from .models import Commande, FicheTechnique, Evaluation

class FicheTechniqueInline(admin.StackedInline):
    model = FicheTechnique
    extra = 1
    can_delete = False

@admin.register(Commande)
class CommandeAdmin(admin.ModelAdmin):
    list_display = ['id', 'client', 'atelier', 'statut_production', 'prix_total', 'date_commande']
    list_filter = ['statut_production', 'mode_paiement']
    search_fields = ['client__full_name', 'atelier__nom_atelier']
    inlines = [FicheTechniqueInline]

@admin.register(FicheTechnique)
class FicheTechniqueAdmin(admin.ModelAdmin):
    list_display = ['commande', 'notes_couturier']

@admin.register(Evaluation)
class EvaluationAdmin(admin.ModelAdmin):
    list_display = ['commande', 'client', 'note', 'date_creation']