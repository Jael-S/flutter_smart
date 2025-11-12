import 'dart:convert';
import 'api_service.dart';

class CheckoutService {
  static Map<String, String> _getHeaders() {
    return ApiService.headers;
  }

  /// Realizar compra (checkout)
  static Future<Map<String, dynamic>> realizarCompra({
    required String metodoPago,
    required String direccionEntrega,
    String? notas,
  }) async {
    try {
      final endpoint = '/api/ventas/checkout/';
      final fullUrl = '${ApiService.baseUrl}$endpoint';
      print('🔗 Realizando compra: $fullUrl');

      final body = {
        'metodo_pago': metodoPago,
        'direccion_entrega': direccionEntrega,
        if (notas != null && notas.isNotEmpty) 'notas': notas,
      };

      final response = await ApiService.post(
        endpoint,
        body,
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
        throw Exception(errorData['message'] ?? 'Error al realizar compra');
      }

      final data = jsonDecode(response.body);

      if (data['success'] == true) {
        print('✅ Compra realizada exitosamente');
        return data;
      } else {
        throw Exception(data['message'] ?? 'Error al realizar compra');
      }
    } on FormatException {
      throw Exception(
        'Error al parsear respuesta. Verifica la URL del backend: ${ApiService.baseUrl}/api/ventas/checkout/'
      );
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }
}



