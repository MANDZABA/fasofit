# users/views.py
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from rest_framework.permissions import IsAuthenticated
from rest_framework_simplejwt.tokens import RefreshToken
from django.contrib.auth import get_user_model
from .serializers import RequestOTPSerializer, VerifyOTPSerializer, ProfileSerializer

User = get_user_model()

# ========================================================
# INSCRIPTION
# ========================================================
class RegisterView(APIView):
    def post(self, request):
        full_name = request.data.get('full_name', '')
        phone_number = request.data.get('phone_number')
        password = request.data.get('password')
        role = request.data.get('role', 'client')

        # Champs atelier (optionnels, seulement pour couturier/designer)
        nom_atelier = request.data.get('nom_atelier', '')
        ville = request.data.get('ville', '')

        if not all([phone_number, password]):
            return Response(
                {'error': 'Telephone et mot de passe requis'},
                status=status.HTTP_400_BAD_REQUEST
            )

        if len(password) < 8:
            return Response(
                {'error': 'Le mot de passe doit contenir au moins 8 caracteres'},
                status=status.HTTP_400_BAD_REQUEST
            )

        if User.objects.filter(phone_number=phone_number).exists():
            return Response(
                {'error': 'Ce numero de telephone est deja utilise'},
                status=status.HTTP_400_BAD_REQUEST
            )

        # Validation pour couturier/designer
        if role in ['couturier', 'designer']:
            if not nom_atelier:
                return Response(
                    {'error': 'Le nom de l\'atelier est requis pour un compte createur'},
                    status=status.HTTP_400_BAD_REQUEST
                )
            if not ville:
                return Response(
                    {'error': 'La ville est requise pour un compte createur'},
                    status=status.HTTP_400_BAD_REQUEST
                )

        user = User.objects.create_user(
            username=phone_number,
            phone_number=phone_number,
            password=password,
            full_name=full_name,
            role=role,
            email='',
        )

        # Creer l'atelier pour couturier/designer
        if role in ['couturier', 'designer']:
            from ateliers.models import Atelier
            Atelier.objects.create(
                user=user,
                nom_atelier=nom_atelier,
                ville=ville,
            )

        refresh = RefreshToken.for_user(user)

        return Response({
            'message': 'Compte cree avec succes',
            'access': str(refresh.access_token),
            'refresh': str(refresh),
            'role': user.role,
            'full_name': user.full_name,
        }, status=status.HTTP_201_CREATED)


# ========================================================
# CONNEXION
# ========================================================
class LoginView(APIView):
    def post(self, request):
        phone_number = request.data.get('phone_number')
        password = request.data.get('password')

        if not all([phone_number, password]):
            return Response(
                {'error': 'Telephone et mot de passe requis'},
                status=status.HTTP_400_BAD_REQUEST
            )

        # Chercher l'utilisateur par phone_number
        try:
            user = User.objects.get(phone_number=phone_number)
        except User.DoesNotExist:
            return Response(
                {'error': 'Numero ou mot de passe incorrect'},
                status=status.HTTP_401_UNAUTHORIZED
            )

        # Verifier le mot de passe
        if not user.check_password(password):
            return Response(
                {'error': 'Numero ou mot de passe incorrect'},
                status=status.HTTP_401_UNAUTHORIZED
            )

        if not user.is_active:
            return Response(
                {'error': 'Compte desactive'},
                status=status.HTTP_403_FORBIDDEN
            )

        refresh = RefreshToken.for_user(user)

        return Response({
            'message': 'Connexion reussie',
            'access': str(refresh.access_token),
            'refresh': str(refresh),
            'role': user.role,
            'full_name': user.full_name,
        }, status=status.HTTP_200_OK)


# ========================================================
# OTP (existant)
# ========================================================
class RequestOTPView(APIView):
    def post(self, request):
        serializer = RequestOTPSerializer(data=request.data)
        if serializer.is_valid():
            phone_number = serializer.validated_data['phone_number']
            return Response({
                "message": f"Code OTP envoye avec succes au {phone_number} (Simulation)."
            }, status=status.HTTP_200_OK)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class VerifyOTPView(APIView):
    def post(self, request):
        serializer = VerifyOTPSerializer(data=request.data)
        if serializer.is_valid():
            phone_number = serializer.validated_data['phone_number']
            otp_code = serializer.validated_data['otp_code']

            if otp_code == "012345":
                user, created = User.objects.get_or_create(
                    phone_number=phone_number,
                    defaults={
                        'username': phone_number,
                        'role': 'client',
                        'email': '',
                    }
                )
                refresh = RefreshToken.for_user(user)
                return Response({
                    "refresh": str(refresh),
                    "access": str(refresh.access_token),
                    "is_new_user": created,
                    "role": user.role,
                    "full_name": user.full_name,
                }, status=status.HTTP_200_OK)
            
            return Response({"error": "Code OTP invalide ou expire."}, status=status.HTTP_400_BAD_REQUEST)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

class CompleteProfileView(APIView):
    def post(self, request):
        phone_number = request.data.get('phone_number')
        full_name = request.data.get('full_name', '')
        password = request.data.get('password')
        role = request.data.get('role', 'client')
        nom_atelier = request.data.get('nom_atelier', '')
        ville = request.data.get('ville', '')

        if not all([phone_number, password, full_name]):
            return Response({'error': 'Champs requis manquants'}, status=status.HTTP_400_BAD_REQUEST)

        try:
            user = User.objects.get(phone_number=phone_number)
        except User.DoesNotExist:
            return Response({'error': 'Utilisateur non trouve'}, status=status.HTTP_404_NOT_FOUND)

        # Mettre à jour l'utilisateur
        user.full_name = full_name
        user.set_password(password)
        user.role = role
        user.save()

        # Creer l'atelier si createur
        if role in ['couturier', 'designer'] and nom_atelier:
            from ateliers.models import Atelier
            Atelier.objects.get_or_create(
                user=user,
                defaults={'nom_atelier': nom_atelier, 'ville': ville}
            )

        refresh = RefreshToken.for_user(user)
        return Response({
            'message': 'Profil complete',
            'access': str(refresh.access_token),
            'refresh': str(refresh),
            'role': user.role,
            'full_name': user.full_name,
        }, status=status.HTTP_200_OK)
    

class ProfileView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        serializer = ProfileSerializer(request.user, context={'request': request})
        return Response(serializer.data)

    def put(self, request):
        serializer = ProfileSerializer(
            request.user, 
            data=request.data, 
            partial=True,
            context={'request': request}
        )
        if serializer.is_valid():
            serializer.save()
            return Response(serializer.data, status=status.HTTP_200_OK)
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)