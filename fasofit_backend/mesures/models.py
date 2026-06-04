from django.db import models
from django.conf import settings

class ProfilMesure(models.Model):
    #Module Profils de mesures (Moi, Enfant, Épouse...) stockés sur le serveur
    GENRE_CHOICES = [('H', 'Homme'), ('F', 'Femme'), ('E', 'Enfant')]
    client = models.ForeignKey(
        settings.AUTH_USER_MODEL, 
        on_delete=models.CASCADE, 
        related_name='profils_mesures',
        limit_choices_to={'role': 'client'}
    )
    nom_profil = models.CharField(max_length=50, help_text="Ex: 'Ma propre taille', 'Mon fils'")
    genre = models.CharField(max_length=1, choices=GENRE_CHOICES)
    
    # Protocole standardisé FasoFit (Saisie en cm)
    tour_cou = models.DecimalField(max_digits=5, decimal_places=1, blank=True, null=True)
    largeur_epaules = models.DecimalField(max_digits=5, decimal_places=1, blank=True, null=True)
    tour_poitrine = models.DecimalField(max_digits=5, decimal_places=1, blank=True, null=True)
    tour_taille = models.DecimalField(max_digits=5, decimal_places=1, blank=True, null=True)
    tour_hanches = models.DecimalField(max_digits=5, decimal_places=1, blank=True, null=True)
    longueur_bras = models.DecimalField(max_digits=5, decimal_places=1, blank=True, null=True)
    longueur_totale = models.DecimalField(max_digits=5, decimal_places=1, blank=True, null=True)
    
    date_mise_a_jour = models.DateTimeField(auto_now=True)

    def __str__(self):
        return f"Mesures [{self.nom_profil}] de {self.client.phone_number}"


class RendezVousMesure(models.Model):
    #Module Rendez-vous planifiés en Point de Mesure"
    STATUT_RDV = [('planifie', 'Planifié'), ('honore', 'Honoré'), ('annule', 'Annulé')]
    client = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, limit_choices_to={'role': 'client'})
    point_mesure = models.ForeignKey('points_mesure.PointDeMesure', on_delete=models.CASCADE, related_name='rendezvous')
    date_heure = models.DateTimeField()
    statut = models.CharField(max_length=15, choices=STATUT_RDV, default='planifie')

    def __str__(self):
        return f"RDV chez {self.point_mesure.nom_point} le {self.date_heure}"