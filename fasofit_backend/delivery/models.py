from django.db import models
from django.conf import settings

class Livraison(models.Model):
    #Module Attribution des courses et validation par photo
    STATUT_LIVRAISON = [('assigne', 'Assigné'), ('en_cours', 'En cours de route'), ('livre', 'Livré')]
    
    commande = models.OneToOneField('orders.Commande', on_delete=models.CASCADE, related_name='livraison')
    livreur = models.ForeignKey(
        settings.AUTH_USER_MODEL, 
        on_delete=models.SET_NULL, 
        null=True, 
        limit_choices_to={'role': 'livreur'},
        related_name='courses'
    )
    statut = models.CharField(max_length=15, choices=STATUT_LIVRAISON, default='assigne')
    creneau_horaire = models.CharField(max_length=100)
    photo_preuve = models.ImageField(upload_to='livraisons/', blank=True, null=True)
    gains_livreur = models.DecimalField(max_digits=8, decimal_places=2, default=0.00)

    def __str__(self):
        return f"Livraison CMD #{self.commande.id} par {self.livreur.username if self.livreur else 'En attente'}"