import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/api_service.dart';
import '../models/producto.dart';

class AdminProductService {
  /// Obtener todos los productos para administración
  static Future<List<Producto>> getProducts({int? pageSize}) async {
    try {
      final queryParams = <String, String>{};
      if (pageSize != null) {
        queryParams['page_size'] = pageSize.toString();
      }
      queryParams['order'] = 'nombre';

      final queryString = queryParams.entries
          .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
          .join('&');
      final endpoint = '/api/productos/admin/${queryString.isNotEmpty ? '?$queryString' : ''}';

      final response = await ApiService.get(endpoint);

      if (response.statusCode != 200) {
        throw Exception('Error HTTP ${response.statusCode}');
      }

      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        final items = data['items'] as List? ?? [];
        return items.map((item) => Producto.fromJson(item)).toList();
      } else {
        throw Exception(data['message'] ?? 'Error al obtener productos');
      }
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }

  /// Crear nuevo producto
  static Future<Map<String, dynamic>> createProduct({
    required String nombre,
    String? descripcion,
    required double precio,
    String? imagen,
    String? categoria,
    String? marca,
    String? proveedor,
    int? stock,
  }) async {
    try {
      final body = {
        'nombre': nombre,
        if (descripcion != null && descripcion.isNotEmpty) 'descripcion': descripcion,
        'precio': precio,
        if (imagen != null && imagen.isNotEmpty) 'imagen': imagen,
        if (categoria != null && categoria.isNotEmpty) 'categoria': categoria,
        if (marca != null && marca.isNotEmpty) 'marca': marca,
        if (proveedor != null && proveedor.isNotEmpty) 'proveedor': proveedor,
        if (stock != null) 'stock': stock,
      };

      final response = await ApiService.post('/api/productos/admin/', body);

      final data = jsonDecode(response.body);
      if (response.statusCode == 201 && data['success'] == true) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Error al crear producto');
      }
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }

  /// Actualizar producto existente
  static Future<Map<String, dynamic>> updateProduct({
    required int id,
    String? nombre,
    String? descripcion,
    double? precio,
    String? imagen,
    String? categoria,
    String? marca,
    String? proveedor,
    int? stock,
  }) async {
    try {
      final body = <String, dynamic>{
        'id': id,
        if (nombre != null) 'nombre': nombre,
        if (descripcion != null) 'descripcion': descripcion,
        if (precio != null) 'precio': precio,
        if (imagen != null) 'imagen': imagen,
        if (categoria != null) 'categoria': categoria,
        if (marca != null) 'marca': marca,
        if (proveedor != null) 'proveedor': proveedor,
        if (stock != null) 'stock': stock,
      };

      final response = await ApiService.put('/api/productos/admin/', body);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Error al actualizar producto');
      }
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }

  /// Eliminar producto
  static Future<Map<String, dynamic>> deleteProduct(int id) async {
    try {
      final response = await ApiService.delete('/api/productos/admin/?id=$id');

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Error al eliminar producto');
      }
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }

  /// Subir imagen a ImgBB
  static Future<String> uploadImage(String imageBase64) async {
    try {
      final response = await ApiService.post(
        '/api/productos/upload-image/',
        {'image': imageBase64},
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data['url'] as String;
      } else {
        throw Exception(data['message'] ?? 'Error al subir imagen');
      }
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }
}


