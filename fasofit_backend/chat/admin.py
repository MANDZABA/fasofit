from django.contrib import admin

# Register your models here.
from django.contrib import admin
from .models import Message

@admin.register(Message)
class MessageAdmin(admin.ModelAdmin):
    list_display = ['commande', 'expediteur', 'texte', 'date_envoi', 'has_photo']
    search_fields = ['texte', 'expediteur__username', 'commande__id']
    list_filter = ['date_envoi']

    def has_photo(self, obj):
        return bool(obj.photo)
    has_photo.boolean = True
    has_photo.short_description = 'Photo ?'