from django.db import models
from django.conf import settings

class ModeleCatalogue(models.Model):
    #Module Modèles créés par les couturiers
    CATEGORIE_CHOICES = [
        ('traditionnel', 'Tenues Traditionnelles (Faso Dan Fani, Koko Dunda...)'),
        ('moderne', 'Modernes / Casual'),
        ('pagne', 'Pagnes'),
        ('bazin', 'Bazin'),
    ]

    GENRE_CHOICES = [
    ('femme', 'Femme'),
    ('homme', 'Homme'),
    ('enfant', 'Enfant'),
    ('mixte', 'Mixte'),
]
    
    # Référence croisée sous forme de chaîne pour éviter l'import direct
    atelier = models.ForeignKey('ateliers.Atelier', on_delete=models.CASCADE, related_name='modeles')
    titre = models.CharField(max_length=150)
    description = models.TextField()        
    genre = models.CharField(max_length=20, choices=GENRE_CHOICES, default='mixte')
    categorie = models.CharField(max_length=255, help_text="Categories: traditionnel, moderne, pagne, bazin")
    prix_de_base = models.DecimalField(max_digits=10, decimal_places=2)
    delai_execution_jours = models.PositiveIntegerField(default=7)
    est_tendance = models.BooleanField(default=False)
    
    # Liste de souhaits / Favoris liée aux clients
    favoris = models.ManyToManyField(
        settings.AUTH_USER_MODEL, 
        blank=True, 
        related_name='modeles_favoris',
        limit_choices_to={'role': 'client'}
    )

    def __str__(self):
        return f"{self.titre} - {self.atelier.nom_atelier}"


class ImageModele(models.Model):
    #Plusieurs photos possibles pour un seul modèle du catalogue
    modele = models.ForeignKey(ModeleCatalogue, on_delete=models.CASCADE, related_name='images')
    image = models.ImageField(upload_to='catalogue/')