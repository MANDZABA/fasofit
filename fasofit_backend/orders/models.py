from django.db import models
from django.conf import settings
from django.core.validators import MinValueValidator, MaxValueValidator

class Commande(models.Model):
    #Module : Cœur du workflow de traitement et de paiement
    STATUT_PRODUCTION = [
        ('commande', 'Commandé'),
        ('confirme', 'Confirmé'),
        ('en_production', 'En production'),
        ('pret', 'Prêt'),
        ('livre', 'Livré'),
    ]
    MODE_LIVRAISON = [('domicile', 'À Domicile'), ('point_relais', 'Point Relais'), ('retrait_couturier', 'Retrait Couturier')]
    MODE_PAIEMENT = [('orange_money', 'Orange Money'), ('moov_money', 'Moov Money'), ('wave', 'Wave'), ('telecel_money', 'Telecel Money'), ('bancaire', 'Carte Bancaire')]

    client = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='commandes', limit_choices_to={'role': 'client'})
    atelier = models.ForeignKey('ateliers.Atelier', on_delete=models.CASCADE, related_name='commandes')
    modele = models.ForeignKey('catalog.ModeleCatalogue', on_delete=models.SET_NULL, null=True)
    
    # Customisation
    tissu_fourni_par_client = models.BooleanField(default=False)
    details_customisation = models.TextField(blank=True, help_text="Couleurs, broderies...")
    
    # Finances
    prix_total = models.DecimalField(max_digits=10, decimal_places=2)
    est_payee = models.BooleanField(default=False)
    mode_paiement = models.CharField(max_length=20, choices=MODE_PAIEMENT)
    
    # Logistique & Suivi (Timeline)
    statut_production = models.CharField(max_length=20, choices=STATUT_PRODUCTION, default='commande')
    mode_livraison = models.CharField(max_length=20, choices=MODE_LIVRAISON)
    adresse_livraison = models.TextField(blank=True, null=True)
    
    date_commande = models.DateTimeField(auto_now_add=True)
    date_livraison_prevue = models.DateField()

    def __str__(self):
        return f"Commande #{self.id} - Statut: {self.statut_production}"


class FicheTechnique(models.Model):
    #Module : Fiche technique de coupe (Mesures immuables figées à la commande)
    commande = models.OneToOneField(Commande, on_delete=models.CASCADE, related_name='fiche_technique')
    mesures_integrees = models.JSONField(help_text="Données anthropométriques du client enregistrées définitivement à la commande")
    notes_couturier = models.TextField(blank=True, help_text="Notes de coupe de l'artisan")


class Evaluation(models.Model):
    #Module Système de notation des commandes reçues
    commande = models.OneToOneField(Commande, on_delete=models.CASCADE, related_name='evaluation')
    client = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, limit_choices_to={'role': 'client'})
    note = models.PositiveIntegerField(validators=[MinValueValidator(1), MaxValueValidator(5)])
    commentaire = models.TextField()
    date_creation = models.DateTimeField(auto_now_add=True)