from rest_framework import serializers
from django.contrib.auth import get_user_model

User = get_user_model()

class RequestOTPSerializer(serializers.Serializer):
    phone_number = serializers.CharField(max_length=15)

class VerifyOTPSerializer(serializers.Serializer):
    phone_number = serializers.CharField(max_length=15)
    otp_code = serializers.CharField(max_length=6)

#SERIALIZER DE PROFIL
class ProfileSerializer(serializers.ModelSerializer):
    class Meta:
        model = User
        fields = ['id', 'first_name', 'last_name', 'phone_number', 'role', 'profile_picture']
        read_only_fields = ['role']