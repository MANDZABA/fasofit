from django.contrib import admin
from .models import Atelier

@admin.register(Atelier)
class AtelierAdmin(admin.ModelAdmin):
    list_display = ['nom_atelier', 'user', 'ville', 'disponibilite_planning']
    search_fields = ['nom_atelier', 'ville', 'user__username']
    list_filter = ['ville', 'disponibilite_planning']