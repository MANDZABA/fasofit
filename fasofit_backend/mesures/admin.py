from django.contrib import admin
from .models import ProfilMesure, RendezVousMesure

@admin.register(ProfilMesure)
class ProfilMesureAdmin(admin.ModelAdmin):
    # Les colonnes visibles pour suivre les fiches de mensurations
    list_display = ['nom_profil', 'client', 'genre', 'date_mise_a_jour']
    # Permet de filtrer rapidement par genre (Homme, Femme, Enfant) ou par fraîcheur des données
    list_filter = ['genre', 'date_mise_a_jour']
    # Permet de retrouver le profil d'un client via son nom de profil, son username ou son numéro de téléphone
    search_fields = ['nom_profil', 'client__username', 'client__phone_number']

@admin.register(RendezVousMesure)
class RendezVousMesureAdmin(admin.ModelAdmin):
    # Idéal pour suivre le flux des rendez-vous en cours sur la plateforme
    list_display = ['id', 'client', 'point_mesure', 'date_heure', 'statut']
    # Filtrer par statut (en_attente, valide, annule) ou par date de RDV
    list_filter = ['statut', 'date_heure']
    # Rechercher par client ou par le nom du centre de mesure agréé
    search_fields = ['client__username', 'client__phone_number', 'point_mesure__nom_point']
    # Trier pour afficher les rendez-vous les plus récents ou imminents en premier
    ordering = ['-date_heure']