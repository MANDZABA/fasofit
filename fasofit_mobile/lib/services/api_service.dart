import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // URL de base pour l'émulateur Android vers le serveur local Django
  static const String baseUrl = "http://10.0.2.2:8000/api";

  // En-têtes de base
  static Map<String, String> _getHeaders(String token) {
    return {
      "Content-Type": "application/json",
      "Accept": "application/json",
      "Authorization": "Bearer $token", // Injection du JWT
    };
  }

  // 1. Récupérer les statistiques du tableau de bord
  static Future<Map<String, dynamic>?> getDashboardStats(String token) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/atelier/dashboard/"),
        headers: _getHeaders(token),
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
        Uri.parse("$baseUrl/atelier/orders/"),
        headers: _getHeaders(token),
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
        Uri.parse("$baseUrl/atelier/orders/$orderId/update-status/"),
        headers: _getHeaders(token),
        body: jsonEncode({"status": newStatus}),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        debugPrint("Erreur Update Status: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      debugPrint("Erreur réseau Update Status: $e");
      return false;
    }
  }
}
