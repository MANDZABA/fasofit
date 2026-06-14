# users/admin.py
from django.contrib import admin
from django.contrib.auth.admin import UserAdmin
from django.contrib.auth import get_user_model

User = get_user_model()

@admin.register(User)
class CustomUserAdmin(UserAdmin):
    # 1. Colonnes visibles
    list_display = ['phone_number', 'full_name', 'email', 'role', 'is_verified', 'is_staff']
    
    # 2. Filtres
    list_filter = ['role', 'is_verified', 'is_staff', 'is_active']
    
    # 3. Recherche
    search_fields = ['phone_number', 'full_name', 'email']
    
    # 4. Tri
    ordering = ['phone_number']

    # 5. Formulaire de modification
    fieldsets = UserAdmin.fieldsets + (
        ('Informations FasoFit', {
            'fields': ('full_name', 'role', 'phone_number', 'profile_picture', 'is_verified'),
        }),
    )

    # 6. Formulaire de creation
    add_fieldsets = UserAdmin.add_fieldsets + (
        ('Informations FasoFit', {
            'fields': ('full_name', 'role', 'phone_number', 'is_verified'),
        }),
    )