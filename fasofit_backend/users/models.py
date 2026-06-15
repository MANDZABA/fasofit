from django.contrib.auth.models import AbstractUser
from django.db import models

class User(AbstractUser):
    ROLE_CHOICES = [
        ('client', 'Client'),
        ('couturier', 'Couturier'),
        ('designer', 'Designer'),
        ('point_mesure', 'Point de Mesure'),
        ('livreur', 'Livreur'),
        ('admin', 'Admin'),
    ]
    
    role = models.CharField(max_length=20, choices=ROLE_CHOICES, default='client')
    phone_number = models.CharField(max_length=15, unique=True, help_text="Format: +226 XX XX XX XX")
    full_name = models.CharField(max_length=255, blank=True)
    profile_picture = models.ImageField(upload_to='profiles/', null=True, blank=True)
    is_verified = models.BooleanField(default=False)

    # On utilise le numéro de téléphone comme identifiant principal au lieu du username
    USERNAME_FIELD = 'phone_number'
    REQUIRED_FIELDS = ['username', 'email', 'role']

    def __str__(self):
        # On récupère le prénom et le nom de l'utilisateur
        nom_complet = f"{self.first_name} {self.last_name}".strip()
        
        # Si le nom complet est renseigné, on l'affiche. 
        # Sinon, on affiche le nom d'utilisateur (username) accompagné du téléphone pour s'y retrouver.
        if nom_complet:
            return nom_complet
        return f"{self.username} ({self.phone_number})"
    
    def get_full_name(self):
        nom_complet = f"{self.first_name} {self.last_name}".strip()
        return nom_complet if nom_complet else self.full_name    