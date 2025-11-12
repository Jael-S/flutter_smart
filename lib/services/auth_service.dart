import 'dart:convert';
import 'package:flutter_smart/services/api_client.dart';

class AuthService {
  final _api = ApiClient.instance;

  Future<Map<String, dynamic>> login({required String email, required String contrasena}) async {
    final res = await _api.post('/api/login/', body: {
      'email': email,
      'contrasena': contrasena,
    });
    final data = json.decode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    if (res.statusCode == 200 && data['success'] == true) {
      return data['user'] as Map<String, dynamic>;
    }
    throw Exception(data['message'] ?? 'Error de autenticación');
  }

  Future<Map<String, dynamic>?> checkSession() async {
    final res = await _api.get('/api/check-session/');
    final data = json.decode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    if (res.statusCode == 200 && data['success'] == true && data['authenticated'] == true) {
      return data['user'] as Map<String, dynamic>;
    }
    return null;
  }

  Future<void> logout() async {
    await _api.post('/api/logout/');
  }
}
