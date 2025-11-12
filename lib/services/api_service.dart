import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  // Cliente HTTP persistente para mantener cookies
  static final http.Client _client = http.Client();
  
  // Almacenar cookies de sesión
  static String? _sessionCookie;

  static String get baseUrl {
    final url = dotenv.env['BASE_URL'] ?? 'http://localhost:8000';
    var cleanUrl = url.replaceAll(RegExp(r'/$'), ''); // Remove trailing slash
    
    // Asegurar que no incluya /api en la base URL
    cleanUrl = cleanUrl.replaceAll(RegExp(r'/api/?$'), '');
    
    // Si la URL es 0.0.0.0, cambiarla a localhost para Flutter
    if (cleanUrl.contains('0.0.0.0')) {
      cleanUrl = cleanUrl.replaceAll('0.0.0.0', 'localhost');
    }
    
    print('🌐 BASE_URL configurada: $cleanUrl');
    return cleanUrl;
  }

  static Map<String, String> get headers {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    // Agregar cookie de sesión si existe
    if (_sessionCookie != null) {
      headers['Cookie'] = _sessionCookie!;
    }
    
    return headers;
  }

  // Extraer cookies de la respuesta y guardarlas
  static void _updateCookies(http.Response response) {
    final setCookieHeader = response.headers['set-cookie'];
    if (setCookieHeader != null) {
      // Extraer la cookie de sesión (sessionid)
      final sessionMatch = RegExp(r'sessionid=([^;]+)').firstMatch(setCookieHeader);
      if (sessionMatch != null) {
        _sessionCookie = 'sessionid=${sessionMatch.group(1)}';
        print('🍪 Cookie de sesión guardada');
      }
    }
  }

  static Future<http.Response> get(String endpoint, {Map<String, String>? headers}) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final allHeaders = Map<String, String>.from(ApiService.headers);
    if (headers != null) {
      allHeaders.addAll(headers);
    }
    
    final response = await _client.get(
      url,
      headers: allHeaders,
    );
    
    _updateCookies(response);
    return response;
  }

  static Future<http.Response> post(
    String endpoint,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final allHeaders = Map<String, String>.from(ApiService.headers);
    if (headers != null) {
      allHeaders.addAll(headers);
    }
    
    final response = await _client.post(
      url,
      headers: allHeaders,
      body: jsonEncode(body),
    );
    
    _updateCookies(response);
    return response;
  }

  static Future<http.Response> put(
    String endpoint,
    Map<String, dynamic> body, {
    Map<String, String>? headers,
  }) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final allHeaders = Map<String, String>.from(ApiService.headers);
    if (headers != null) {
      allHeaders.addAll(headers);
    }
    
    final response = await _client.put(
      url,
      headers: allHeaders,
      body: jsonEncode(body),
    );
    
    _updateCookies(response);
    return response;
  }

  static Future<http.Response> delete(String endpoint, {Map<String, String>? headers}) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final allHeaders = Map<String, String>.from(ApiService.headers);
    if (headers != null) {
      allHeaders.addAll(headers);
    }
    
    final response = await _client.delete(
      url,
      headers: allHeaders,
    );
    
    _updateCookies(response);
    return response;
  }

  // Limpiar cookies al cerrar sesión
  static void clearCookies() {
    _sessionCookie = null;
    print('🍪 Cookies limpiadas');
  }
}

