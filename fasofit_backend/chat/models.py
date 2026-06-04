from django.db import models
from django.conf import settings

class Message(models.Model):
    #Module Fil de discussions sécurisés attachés à chaque commande
    commande = models.ForeignKey('orders.Commande', on_delete=models.CASCADE, related_name='messages')
    expediteur = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE)
    texte = models.TextField(blank=True)
    image_jointe = models.ImageField(upload_to='chats/', blank=True, null=True)
    date_envoi = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Msg de {self.expediteur.phone_number} pour CMD #{self.commande.id}"