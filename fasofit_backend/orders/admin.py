from django.contrib import admin
from .models import Commande, FicheTechnique, Evaluation

admin.site.register(Commande)
admin.site.register(FicheTechnique)
admin.site.register(Evaluation)