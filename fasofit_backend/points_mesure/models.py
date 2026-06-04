from django.db import models
from django.conf import settings

class PointDeMesure(models.Model):
    #Module Points de mesure agréés pour la saisie numérique standardisée
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL, 
        on_delete=models.CASCADE, 
        related_name='point_mesure',
        limit_choices_to={'role': 'point_mesure'}
    )
    nom_point = models.CharField(max_length=150)
    adresse_precise = models.CharField(max_length=255)
    ville = models.CharField(max_length=100, default="Ouagadougou")
    latitude = models.FloatField(help_text="Pour la carte interactive du client")
    longitude = models.FloatField(help_text="Pour la carte interactive du client")
    taux_commission = models.DecimalField(max_digits=5, decimal_places=2, default=10.00, help_text="En % par rdv")

    def __str__(self):
        return f"{self.nom_point} ({self.ville})"