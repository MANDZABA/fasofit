from django.contrib import admin
from django.contrib.auth.admin import UserAdmin
from django.contrib.auth import get_user_model

User = get_user_model()

@admin.register(User)
class CustomUserAdmin(UserAdmin):
    # 1. Les colonnes visibles dans la liste des utilisateurs
    list_display = ['username', 'email', 'phone_number', 'role', 'is_verified', 'is_staff']
    
    # 2. Les filtres latéraux pour chercher par rôle ou statut
    list_filter = ['role', 'is_verified', 'is_staff', 'is_active']
    
    # 3. La barre de recherche (recherche par nom, email ou numéro de téléphone au Burkina)
    search_fields = ['username', 'email', 'phone_number']
    
    # 4. Tri par défaut (les plus récents en premier si tu as un champ date_joined, sinon par username)
    ordering = ['username']

    # 5. Configuration des formulaires de modification pour inclure tes champs personnalisés
    fieldsets = UserAdmin.fieldsets + (
        ('Informations FasoFit', {
            'fields': ('role', 'phone_number', 'is_verified'),
        }),
    )

    # 6. Configuration du formulaire de création d'un utilisateur depuis l'admin
    add_fieldsets = UserAdmin.add_fieldsets + (
        ('Informations FasoFit', {
            'fields': ('role', 'phone_number', 'is_verified'),
        }),
    )