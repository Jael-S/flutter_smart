import 'dart:convert';
import '../models/carrito.dart';
import 'api_service.dart';

class CartService {
  static Map<String, String> _getHeaders() {
    return ApiService.headers;
  }

  /// Obtener el carrito del usuario
  static Future<Carrito> getCarrito() async {
    try {
      final endpoint = '/api/ventas/carrito/';
      final fullUrl = '${ApiService.baseUrl}$endpoint';
      print('🔗 Obteniendo carrito: $fullUrl');

      final response = await ApiService.get(endpoint, headers: _getHeaders());

      if (response.body.trim().startsWith('<!DOCTYPE') ||
          response.body.trim().startsWith('<html')) {
        throw Exception(
          'El servidor devolvió HTML. Verifica la URL: $fullUrl'
        );
      }

      if (response.statusCode != 200) {
        throw Exception(
          'Error HTTP ${response.statusCode}: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}'
        );
      }

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        print('✅ Carrito obtenido: ${data['data']['total_items']} items');
        return Carrito.fromJson(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Error al obtener carrito');
      }
    } on FormatException {
      throw Exception(
        'Error al parsear JSON. Verifica la URL del backend: ${ApiService.baseUrl}/api/ventas/carrito/'
      );
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }

  /// Agregar producto al carrito
  static Future<Map<String, dynamic>> addToCarrito(int productoId, {int cantidad = 1}) async {
    try {
      final endpoint = '/api/ventas/carrito/';
      final fullUrl = '${ApiService.baseUrl}$endpoint';
      print('🔗 Agregando al carrito: $fullUrl');

      final response = await ApiService.post(
        endpoint,
        {
          'producto_id': productoId,
          'cantidad': cantidad,
        },
        headers: _getHeaders(),
      );

      if (response.body.trim().startsWith('<!DOCTYPE') ||
          response.body.trim().startsWith('<html')) {
        throw Exception(
          'El servidor devolvió HTML. Verifica la URL: $fullUrl'
        );
      }

      if (response.statusCode != 200) {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Error al agregar al carrito');
      }

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        print('✅ Producto agregado al carrito');
        return data;
      } else {
        throw Exception(data['message'] ?? 'Error al agregar al carrito');
      }
    } on FormatException {
      throw Exception(
        'Error al parsear respuesta. Verifica la URL del backend: ${ApiService.baseUrl}/api/ventas/carrito/'
      );
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }

  /// Actualizar cantidad de un item en el carrito
  static Future<Map<String, dynamic>> updateItemCarrito(int itemId, int cantidad) async {
    try {
      final endpoint = '/api/ventas/carrito/';
      final fullUrl = '${ApiService.baseUrl}$endpoint';
      print('🔗 Actualizando item del carrito: $fullUrl');

      final response = await ApiService.put(
        endpoint,
        {
          'item_id': itemId,
          'cantidad': cantidad,
        },
        headers: _getHeaders(),
      );

      if (response.body.trim().startsWith('<!DOCTYPE') ||
          response.body.trim().startsWith('<html')) {
        throw Exception(
          'El servidor devolvió HTML. Verifica la URL: $fullUrl'
        );
      }

      if (response.statusCode != 200) {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Error al actualizar carrito');
      }

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        print('✅ Item actualizado en el carrito');
        return data;
      } else {
        throw Exception(data['message'] ?? 'Error al actualizar carrito');
      }
    } on FormatException {
      throw Exception(
        'Error al parsear respuesta. Verifica la URL del backend: ${ApiService.baseUrl}/api/ventas/carrito/'
      );
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }

  /// Eliminar item del carrito
  static Future<Map<String, dynamic>> removeFromCarrito(int itemId) async {
    try {
      final endpoint = '/api/ventas/carrito/?item_id=$itemId';
      final fullUrl = '${ApiService.baseUrl}$endpoint';
      print('🔗 Eliminando item del carrito: $fullUrl');

      final response = await ApiService.delete(endpoint, headers: _getHeaders());

      if (response.body.trim().startsWith('<!DOCTYPE') ||
          response.body.trim().startsWith('<html')) {
        throw Exception(
          'El servidor devolvió HTML. Verifica la URL: $fullUrl'
        );
      }

      if (response.statusCode != 200) {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Error al eliminar del carrito');
      }

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        print('✅ Item eliminado del carrito');
        return data;
      } else {
        throw Exception(data['message'] ?? 'Error al eliminar del carrito');
      }
    } on FormatException {
      throw Exception(
        'Error al parsear respuesta. Verifica la URL del backend: ${ApiService.baseUrl}/api/ventas/carrito/'
      );
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }

  /// Limpiar todo el carrito
  static Future<Map<String, dynamic>> clearCarrito() async {
    try {
      final endpoint = '/api/ventas/carrito/management/';
      final fullUrl = '${ApiService.baseUrl}$endpoint';
      print('🔗 Limpiando carrito: $fullUrl');

      final response = await ApiService.post(
        endpoint,
        {'action': 'clear'},
        headers: _getHeaders(),
      );

      if (response.body.trim().startsWith('<!DOCTYPE') ||
          response.body.trim().startsWith('<html')) {
        throw Exception(
          'El servidor devolvió HTML. Verifica la URL: $fullUrl'
        );
      }

      if (response.statusCode != 200) {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Error al limpiar carrito');
      }

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        print('✅ Carrito limpiado');
        return data;
      } else {
        throw Exception(data['message'] ?? 'Error al limpiar carrito');
      }
    } on FormatException {
      throw Exception(
        'Error al parsear respuesta. Verifica la URL del backend: ${ApiService.baseUrl}/api/ventas/carrito/management/'
      );
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }

  /// Aplicar descuento
  static Future<Map<String, dynamic>> applyDiscount(String codigoDescuento) async {
    try {
      final endpoint = '/api/ventas/carrito/management/';
      final fullUrl = '${ApiService.baseUrl}$endpoint';
      print('🔗 Aplicando descuento: $fullUrl');

      final response = await ApiService.post(
        endpoint,
        {
          'action': 'apply_discount',
          'codigo_descuento': codigoDescuento,
        },
        headers: _getHeaders(),
      );

      if (response.body.trim().startsWith('<!DOCTYPE') ||
          response.body.trim().startsWith('<html')) {
        throw Exception(
          'El servidor devolvió HTML. Verifica la URL: $fullUrl'
        );
      }

      if (response.statusCode != 200) {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Error al aplicar descuento');
      }

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        print('✅ Descuento aplicado');
        return data;
      } else {
        throw Exception(data['message'] ?? 'Error al aplicar descuento');
      }
    } on FormatException {
      throw Exception(
        'Error al parsear respuesta. Verifica la URL del backend: ${ApiService.baseUrl}/api/ventas/carrito/management/'
      );
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }
}



