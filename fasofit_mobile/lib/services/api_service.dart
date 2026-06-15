import 'dart:convert';
import 'dart:io'; // Gère les fichiers (images du profil)
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:developer' as developer;

class ApiService {
  static String get baseUrl {
    if (kIsWeb) return "http://127.0.0.1:8000/api";
    if (Platform.isAndroid) return "http://10.0.2.2:8000/api";
    return "http://127.0.0.1:8000/api";
  }

  static Map<String, String> _headers({String? token}) {
    final headers = {
      "Content-Type": "application/json",
      "Accept": "application/json",
    };
    if (token != null) {
      headers["Authorization"] = "Bearer $token";
    }
    return headers;
  }

  // ========================================================
  // AUTHENTIFICATION - LOGIN / SIGNUP
  // ========================================================

  // Inscription
  static Future<Map<String, dynamic>?> signup({
    required String fullName,
    required String phoneNumber,
    required String password,
    required String role,
    String? nomAtelier,
    String? ville,
  }) async {
    final url = Uri.parse('$baseUrl/users/register/');

    try {
      final body = {
        'full_name': fullName,
        'phone_number': phoneNumber,
        'password': password,
        'role': role,
      };
      // Ajouter les champs atelier si fournis
      if (nomAtelier != null && nomAtelier.isNotEmpty) {
        body['nom_atelier'] = nomAtelier;
      }
      if (ville != null && ville.isNotEmpty) {
        body['ville'] = ville;
      }

      final response = await http
          .post(url, headers: _headers(), body: json.encode(body))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        await _saveTokens(data);
        return data;
      }
      return null;
    } catch (e) {
      developer.log('Signup error: $e', name: 'ApiService');
      return null;
    }
  }

  // Connexion par téléphone + mot de passe
  static Future<Map<String, dynamic>?> login({
    required String phoneNumber,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/users/login/');

    try {
      final response = await http
          .post(
            url,
            headers: _headers(),
            body: json.encode({
              'phone_number': phoneNumber,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await _saveTokens(data);
        return data;
      }
      return null;
    } catch (e) {
      developer.log('Login error: $e', name: 'ApiService');
      return null;
    }
  }

  // OTP - Demander
  static Future<bool> requestOTP(String phoneNumber) async {
    final url = Uri.parse('$baseUrl/users/request-otp/');
    try {
      final response = await http
          .post(
            url,
            headers: _headers(),
            body: json.encode({'phone_number': phoneNumber}),
          )
          .timeout(const Duration(seconds: 15));
      return response.statusCode == 200;
    } catch (e) {
      developer.log('Request OTP error: $e', name: 'ApiService');
      return false;
    }
  }

  // OTP - Vérifier
  static Future<Map<String, dynamic>?> verifyOTP(
    String phoneNumber,
    String otpCode,
  ) async {
    final url = Uri.parse('$baseUrl/users/verify-otp/');
    try {
      final response = await http
          .post(
            url,
            headers: _headers(),
            body: json.encode({
              'phone_number': phoneNumber,
              'otp_code': otpCode,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await _saveTokens(data);
        return data;
      }
      return null;
    } catch (e) {
      developer.log('Verify OTP error: $e', name: 'ApiService');
      return null;
    }
  }

  // Sauvegarde des tokens
  static Future<void> _saveTokens(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    if (data['access'] != null) {
      await prefs.setString('user_token', data['access']);
    }
    if (data['refresh'] != null) {
      await prefs.setString('refresh_token', data['refresh']);
    }
    if (data['role'] != null) {
      await prefs.setString('user_role', data['role']);
    }
    if (data['full_name'] != null) {
      await prefs.setString('user_name', data['full_name']);
    }
  }

  static Future<Map<String, dynamic>?> completeProfile({
    required String phoneNumber,
    required String fullName,
    required String password,
    required String role,
    String? nomAtelier,
    String? ville,
  }) async {
    final url = Uri.parse('$baseUrl/users/complete-profile/');

    try {
      final body = {
        'phone_number': phoneNumber,
        'full_name': fullName,
        'password': password,
        'role': role,
      };
      if (nomAtelier != null) body['nom_atelier'] = nomAtelier;
      if (ville != null) body['ville'] = ville;

      final response = await http
          .post(url, headers: _headers(), body: json.encode(body))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await _saveTokens(data);
        return data;
      }
      return null;
    } catch (e) {
      developer.log('Complete profile error: $e', name: 'ApiService');
      return null;
    }
  }

  // ========================================================
  // --- GESTION DU PROFIL UTILISATEUR ---
  // ========================================================

  // 1. Récupérer les informations du profil utilisateur connecté
  static Future<Map<String, dynamic>?> getProfile(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/profile/'),
        headers: _headers(token: token),
      );

      if (response.statusCode == 200) {
        return json.decode(utf8.decode(response.bodyBytes));
      } else {
        developer.log(
          'Erreur GET Profile : ${response.statusCode}',
          name: 'FasoFit_Profile',
        );
        return null;
      }
    } catch (e) {
      developer.log('Crash GET Profile : $e', name: 'FasoFit_Profile');
      return null;
    }
  }

  // 2. Mettre à jour le profil avec support Multipart pour l'image
  static Future<bool> updateProfile({
    required String token,
    String? fullName,
    String? phoneNumber,
    File? imageFile,
  }) async {
    final uri = Uri.parse('$baseUrl/users/profile/');
    var request = http.MultipartRequest('PUT', uri);

    request.headers.addAll({"Authorization": "Bearer $token"});

    if (fullName != null && fullName.isNotEmpty) {
      request.fields['full_name'] = fullName;
    }
    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      request.fields['phone_number'] = phoneNumber;
    }

    if (imageFile != null) {
      var pic = await http.MultipartFile.fromPath(
        'profile_picture',
        imageFile.path,
      );
      request.files.add(pic);
    }

    try {
      var response = await request.send();
      return response.statusCode == 200;
    } catch (e) {
      developer.log('Crash PUT Profile : $e', name: 'FasoFit_Profile');
      return false;
    }
  }

  // ========================================================
  // --- TABLEAU DE BORD ATELIER (TON CODE EXISTANT) ---
  // ========================================================

  // 1. Récupérer les statistiques du tableau de bord
  static Future<Map<String, dynamic>?> getDashboardStats(String token) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/ateliers/liste/"),
        headers: _headers(token: token),
      );

      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes));
      } else {
        debugPrint(
          "Erreur Dashboard: ${response.statusCode} - ${response.body}",
        );
        return null;
      }
    } catch (e) {
      debugPrint("Erreur réseau Dashboard: $e");
      return null;
    }
  }

  // 2. Récupérer les commandes en production
  static Future<List<dynamic>?> getProductionOrders(String token) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/orders/ateliers/"),
        headers: _headers(token: token),
      );

      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
      } else {
        debugPrint("Erreur Orders: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      debugPrint("Erreur réseau Orders: $e");
      return null;
    }
  }

  // 3. Mettre à jour le statut d'une commande (ex: En Coupe -> En Couture)
  static Future<bool> updateOrderStatus(
    String token,
    String orderId,
    String newStatus,
  ) async {
    try {
      final response = await http.patch(
        Uri.parse("$baseUrl/orders/ateliers/$orderId/update-status/"),
        headers: _headers(token: token),
        body: jsonEncode({"status": newStatus}),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Erreur réseau Update Status: $e");
      return false;
    }
  }

  // Créer un modèle dans mon catalogue
  static Future<Map<String, dynamic>?> createModeleWithImages({
    required String token,
    required String titre,
    required String description,
    required double prixDeBase,
    required String categorie,
    required String genre,
    int? delaiExecutionJours,
    required List<File> images,
  }) async {
    final uri = Uri.parse('$baseUrl/catalog/mon-catalogue/');
    var request = http.MultipartRequest('POST', uri);
    request.headers.addAll({"Authorization": "Bearer $token"});

    request.fields['titre'] = titre;
    request.fields['description'] = description;
    request.fields['prix_de_base'] = prixDeBase.toString();
    request.fields['categorie'] = categorie;
    request.fields['genre'] = genre;
    if (delaiExecutionJours != null) {
      request.fields['delai_execution_jours'] = delaiExecutionJours.toString();
    }

    for (final img in images) {
      request.files.add(await http.MultipartFile.fromPath('images', img.path));
    }

    try {
      final response = await request.send();
      if (response.statusCode == 201) {
        final body = await response.stream.bytesToString();
        return json.decode(body);
      }
      return null;
    } catch (e) {
      debugPrint("Create modele with images error: $e");
      return null;
    }
  }

  static Future<List<dynamic>?> getCatalogueDecouverte({
    String? categorie,
    String? search,
    String? genre,
    String? ville,
    String? prixMax,
    String? delaiMax,
    String? tendance,
  }) async {
    try {
      String url = "$baseUrl/catalog/decouverte/";
      final params = <String, String>{};
      if (categorie != null) params['categorie'] = categorie;
      if (search != null) params['search'] = search;
      if (genre != null) params['genre'] = genre;
      if (ville != null && ville.isNotEmpty) params['ville'] = ville;
      if (prixMax != null && prixMax.isNotEmpty) params['prix_max'] = prixMax;
      if (delaiMax != null && delaiMax.isNotEmpty) {
        params['delai_max'] = delaiMax;
      }
      if (tendance != null && tendance == 'true') params['tendance'] = 'true';
      if (params.isNotEmpty) url += "?${Uri(queryParameters: params).query}";

      final response = await http.get(Uri.parse(url), headers: _headers());
      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
      }
      return null;
    } catch (e) {
      debugPrint("Catalogue error: $e");
      return null;
    }
  }

  //ajout dimage a existant
  static Future<bool> addImageToModele({
    required String token,
    required int modeleId,
    required File imageFile,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/catalog/mon-catalogue/$modeleId/add-image/',
    );
    var request = http.MultipartRequest('POST', uri);
    request.headers.addAll({"Authorization": "Bearer $token"});
    request.files.add(
      await http.MultipartFile.fromPath('image', imageFile.path),
    );

    try {
      final response = await request.send();
      return response.statusCode == 201;
    } catch (e) {
      debugPrint("Add image error: $e");
      return false;
    }
  }

  // Catalogue - Mon catalogue (couturier)
  static Future<List<dynamic>?> getMonCatalogue(String token) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/catalog/mon-catalogue/"),
        headers: _headers(token: token),
      );
      if (response.statusCode == 200) {
        return jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
      }
      return null;
    } catch (e) {
      debugPrint("Mon catalogue error: $e");
      return null;
    }
  }

  // Modifier un modèle
  static Future<bool> updateModele({
    required String token,
    required int modeleId,
    required String titre,
    required String description,
    required double prixDeBase,
    required String categorie,
    required String genre,
    int? delaiExecutionJours,
  }) async {
    final url = Uri.parse('$baseUrl/catalog/mon-catalogue/$modeleId/');
    try {
      final body = {
        'titre': titre,
        'description': description,
        'prix_de_base': prixDeBase.toString(),
        'categorie': categorie,
        'genre': genre,
      };
      if (delaiExecutionJours != null) {
        body['delai_execution_jours'] = delaiExecutionJours.toString();
      }
      final response = await http.patch(
        url,
        headers: _headers(token: token),
        body: json.encode(body),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Update modele error: $e");
      return false;
    }
  }

  // Supprimer un modèle
  static Future<bool> deleteModele({
    required String token,
    required int modeleId,
  }) async {
    final url = Uri.parse('$baseUrl/catalog/mon-catalogue/$modeleId/');
    try {
      final response = await http.delete(url, headers: _headers(token: token));
      return response.statusCode == 204;
    } catch (e) {
      debugPrint("Delete modele error: $e");
      return false;
    }
  }
}
