from django.contrib import admin
from .models import Livraison

@admin.register(Livraison)
class LivraisonAdmin(admin.ModelAdmin):
    # Permet de voir en un coup d'œil qui livre quoi et où ça en est
    list_display = ['id', 'get_cmd_ref', 'livreur', 'statut', 'creneau_horaire', 'gains_livreur']
    list_filter = ['statut', 'creneau_horaire']
    search_fields = ['commande__id', 'livreur__username', 'livreur__phone_number']

    # Petite fonction pour afficher "CMD-0042" au lieu de juste l'ID dans la liste admin
    def get_cmd_ref(self, obj):
        return f"CMD-{str(obj.commande.id).zfill(4)}"
    get_cmd_ref.short_description = 'Référence Commande'