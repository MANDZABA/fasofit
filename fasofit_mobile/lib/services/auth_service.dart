import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const String baseUrl = 'http://10.0.2.2:8000/api/users';
  final _storage = const FlutterSecureStorage();

  Future<bool> requestOtp(String phoneNumber) async {
    final url = Uri.parse('$baseUrl/request-otp/');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone_number': phoneNumber}),
      );
      return response.statusCode == 200;
    } catch (e) {
      // 2. REMPLACE print PAR debugPrint
      debugPrint('Erreur lors de la demande OTP: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> verifyOtp(
    String phoneNumber,
    String otpCode,
  ) async {
    final url = Uri.parse('$baseUrl/verify-otp/');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone_number': phoneNumber, 'otp_code': otpCode}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // 3. ON SAUVEGARDE LES TOKENS SUR LE DISQUE DU TÉLÉPHONE
        await _storage.write(key: 'access_token', value: data['access']);
        await _storage.write(key: 'refresh_token', value: data['refresh']);
        await _storage.write(key: 'user_role', value: data['role']);

        return data;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Fonction bonus pour vérifier au démarrage de l'app si l'utilisateur est déjà connecté
  Future<String?> isLoggedIn() async {
    return await _storage.read(key: 'access_token');
  }

  // Fonction pour se déconnecter
  Future<void> logout() async {
    await _storage.deleteAll();
  }
}
