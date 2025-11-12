import 'dart:convert';
import '../services/api_service.dart';

class Categoria {
  final int id;
  final String nombre;
  final String? descripcion;

  Categoria({
    required this.id,
    required this.nombre,
    this.descripcion,
  });

  factory Categoria.fromJson(Map<String, dynamic> json) {
    return Categoria(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
    );
  }
}

class CategoriaService {
  /// Obtener todas las categorías
  static Future<List<Categoria>> getCategorias() async {
    try {
      final response = await ApiService.get('/api/productos/categorias/');

      if (response.statusCode != 200) {
        throw Exception('Error HTTP ${response.statusCode}');
      }

      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        final categorias = data['categorias'] as List? ?? [];
        return categorias.map((cat) => Categoria.fromJson(cat)).toList();
      } else {
        throw Exception(data['message'] ?? 'Error al obtener categorías');
      }
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }

  /// Crear nueva categoría
  static Future<Map<String, dynamic>> createCategoria({
    required String nombre,
    String? descripcion,
  }) async {
    try {
      final body = {
        'nombre': nombre,
        if (descripcion != null && descripcion.isNotEmpty) 'descripcion': descripcion,
      };

      final response = await ApiService.post('/api/productos/categorias/', body);

      final data = jsonDecode(response.body);
      if (response.statusCode == 201 && data['success'] == true) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Error al crear categoría');
      }
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }

  /// Actualizar categoría existente
  static Future<Map<String, dynamic>> updateCategoria({
    required int id,
    String? nombre,
    String? descripcion,
  }) async {
    try {
      final body = <String, dynamic>{
        'id': id,
        if (nombre != null) 'nombre': nombre,
        if (descripcion != null) 'descripcion': descripcion,
      };

      final response = await ApiService.put('/api/productos/categorias/', body);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Error al actualizar categoría');
      }
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }

  /// Eliminar categoría
  static Future<Map<String, dynamic>> deleteCategoria(int id) async {
    try {
      final response = await ApiService.delete('/api/productos/categorias/?id=$id');

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Error al eliminar categoría');
      }
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }
}


