from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from rest_framework.permissions import IsAuthenticated
from rest_framework_simplejwt.tokens import RefreshToken
from django.contrib.auth import get_user_model
from .serializers import RequestOTPSerializer, VerifyOTPSerializer, ProfileSerializer

User = get_user_model()

class RequestOTPView(APIView):
    def post(self, request):
        serializer = RequestOTPSerializer(data=request.data)
        if serializer.is_valid():
            phone_number = serializer.validated_data['phone_number']
            
            # TODO: Intégrer ici le service d'envoi de SMS (ex: Orange, Wave, Twilio...)
            # Pour le moment, on simule que tout s'est bien passé
            
            return Response({
                "message": f"Code OTP envoyé avec succès au {phone_number} (Simulation)."
            }, status=status.HTTP_200_OK)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class VerifyOTPView(APIView):
    def post(self, request):
        serializer = VerifyOTPSerializer(data=request.data)
        if serializer.is_valid():
            phone_number = serializer.validated_data['phone_number']
            otp_code = serializer.validated_data['otp_code']

            # Code de test temporaire pour le développement
            if otp_code == "012345":
                # On cherche ou on crée par phone_number. 
                # On passe le username dans 'defaults' car AbstractUser exige qu'il soit renseigné et unique.
                user, created = User.objects.get_or_create(
                    phone_number=phone_number,
                    defaults={
                        'username': phone_number,  # On utilise le numéro comme username par défaut
                        'role': 'client'           # Rôle par défaut selon ton modèle
                    }
                )
                
                # Génération des jetons JWT
                refresh = RefreshToken.for_user(user)
                
                return Response({
                    "refresh": str(refresh),
                    "access": str(refresh.access_token),
                    "is_new_user": created,
                    "role": user.role
                }, status=status.HTTP_200_OK)
            
            return Response({"error": "Code OTP invalide ou expiré."}, status=status.HTTP_400_BAD_REQUEST)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)
    
class ProfileView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        serializer = ProfileSerializer(request.user)
        return Response(serializer.data)

    def put(self, request):
        serializer = ProfileSerializer(request.user, data=request.data, partial=True)
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_200_OK)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)