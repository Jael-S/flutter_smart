import 'dart:convert';
import 'api_service.dart';

class HistorialService {
  static Map<String, String> _getHeaders() {
    return ApiService.headers;
  }

  /// Obtener historial de ventas del cliente autenticado
  static Future<Map<String, dynamic>> obtenerHistorialVentas({
    String? fechaDesde,
    String? fechaHasta,
    String? estado,
    String? metodoPago,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'page_size': pageSize.toString(),
      };

      if (fechaDesde != null && fechaDesde.isNotEmpty) {
        queryParams['fecha_desde'] = fechaDesde;
      }
      if (fechaHasta != null && fechaHasta.isNotEmpty) {
        queryParams['fecha_hasta'] = fechaHasta;
      }
      if (estado != null && estado.isNotEmpty && estado != 'Todos') {
        queryParams['estado'] = estado;
      }
      if (metodoPago != null && metodoPago.isNotEmpty && metodoPago != 'Todos') {
        queryParams['metodo_pago'] = metodoPago;
      }

      final queryString = queryParams.entries
          .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final endpoint = '/api/ventas/historial/?$queryString';
      final fullUrl = '${ApiService.baseUrl}$endpoint';
      print('🔗 Obteniendo historial: $fullUrl');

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
        print('✅ Historial obtenido: ${data['ventas']?.length ?? 0} ventas');
        return data;
      } else {
        throw Exception(data['message'] ?? 'Error al obtener historial');
      }
    } on FormatException {
      throw Exception(
        'Error al parsear JSON. Verifica la URL del backend: ${ApiService.baseUrl}/api/ventas/historial/'
      );
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }
}



