from django.db import models
from django.conf import settings

class Atelier(models.Model):
    #Module 3.2.5 : Profil de l'Atelier / Couturier / Designer
    user = models.OneToOneField(
        settings.AUTH_USER_MODEL, 
        on_delete=models.CASCADE, 
        related_name='atelier',
        limit_choices_to={'role__in': ['couturier', 'designer']}
    )
    nom_atelier = models.CharField(max_length=150)
    description = models.TextField(blank=True)
    ville = models.CharField(max_length=100, default="Ouagadougou")
    photo_couverture = models.ImageField(upload_to='ateliers/', blank=True, null=True)
    solde_portefeuille = models.DecimalField(max_digits=12, decimal_places=2, default=0.00)
    disponibilite_planning = models.BooleanField(default=True, help_text="Prend des commandes actuellement")

    def __str__(self):
        return f"{self.nom_atelier} ({self.user.get_role_display()})"


class Reversement(models.Model):
    #Module Historique des demandes de retrait d'argent
    STATUT_REVERSEMENT = [('en_cours', 'En traitement'), ('succes', 'Effectué'), ('echec', 'Échoué')]
    
    atelier = models.ForeignKey(Atelier, on_delete=models.CASCADE, related_name='reversements')
    montant = models.DecimalField(max_digits=10, decimal_places=2)
    methode_retrait = models.CharField(max_length=30, help_text="Ex: Orange Money, Wave, Telecel Money")
    statut = models.CharField(max_length=15, choices=STATUT_REVERSEMENT, default='en_cours')
    date_demande = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Retrait {self.montant} FCFA - {self.atelier.nom_atelier} ({self.statut})"