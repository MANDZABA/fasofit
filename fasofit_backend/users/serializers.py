# users/serializers.py
from rest_framework import serializers
from django.contrib.auth import get_user_model

User = get_user_model()

class RequestOTPSerializer(serializers.Serializer):
    phone_number = serializers.CharField(max_length=15)

class VerifyOTPSerializer(serializers.Serializer):
    phone_number = serializers.CharField(max_length=15)
    otp_code = serializers.CharField(max_length=6)

class ProfileSerializer(serializers.ModelSerializer):
    profile_picture_url = serializers.SerializerMethodField()
    full_name = serializers.CharField(required=False, allow_blank=True)
    
    class Meta:
        model = User
        fields = [
            'id', 'full_name', 'first_name', 'last_name', 
            'phone_number', 'role', 'profile_picture', 
            'profile_picture_url'
        ]
        read_only_fields = ['role', 'phone_number']
    
    def get_profile_picture_url(self, obj):
        if obj.profile_picture and hasattr(obj.profile_picture, 'url'):
            request = self.context.get('request')
            if request:
                return request.build_absolute_uri(obj.profile_picture.url)
            return obj.profile_picture.url
        return None
    
    def update(self, instance, validated_data):
        # Gerer full_name -> first_name + last_name
        full_name = validated_data.pop('full_name', None)
        if full_name:
            name_parts = full_name.strip().split(' ', 1)
            instance.first_name = name_parts[0] if len(name_parts) > 0 else ''
            instance.last_name = name_parts[1] if len(name_parts) > 1 else ''
            instance.full_name = full_name
        
        return super().update(instance, validated_data)