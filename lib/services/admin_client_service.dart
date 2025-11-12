import 'dart:convert';
import '../services/api_service.dart';

class AdminCliente {
  final int id;
  final String nombre;
  final String apellido;
  final String email;
  final String telefono;
  final String direccion;
  final String ciudad;
  final String estado;
  final int totalCompras;
  final double montoTotal;
  final String? ultimaCompra;

  AdminCliente({
    required this.id,
    required this.nombre,
    required this.apellido,
    required this.email,
    required this.telefono,
    required this.direccion,
    required this.ciudad,
    required this.estado,
    required this.totalCompras,
    required this.montoTotal,
    this.ultimaCompra,
  });

  factory AdminCliente.fromJson(Map<String, dynamic> json) {
    return AdminCliente(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      apellido: json['apellido'] as String? ?? '',
      email: json['email'] as String,
      telefono: json['telefono'] as String? ?? '',
      direccion: json['direccion'] as String? ?? '',
      ciudad: json['ciudad'] as String? ?? '',
      estado: json['estado'] as String? ?? 'Activo',
      totalCompras: json['total_compras'] as int? ?? 0,
      montoTotal: (json['monto_total'] as num?)?.toDouble() ?? 0.0,
      ultimaCompra: json['ultima_compra'] as String?,
    );
  }
}

class AdminClientService {
  /// Obtener detalles de un cliente
  static Future<AdminCliente> getCliente(int id) async {
    try {
      final response = await ApiService.get('/api/clientes/$id/');

      if (response.statusCode != 200) {
        throw Exception('Error HTTP ${response.statusCode}');
      }

      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return AdminCliente.fromJson(data['cliente']);
      } else {
        throw Exception(data['message'] ?? 'Error al obtener cliente');
      }
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }

  /// Actualizar cliente
  static Future<Map<String, dynamic>> updateCliente({
    required int id,
    String? nombre,
    String? apellido,
    String? email,
    String? telefono,
    String? direccion,
    String? ciudad,
    String? estado,
  }) async {
    try {
      final body = <String, dynamic>{
        'id': id,
        if (nombre != null) 'nombre': nombre,
        if (apellido != null) 'apellido': apellido,
        if (email != null) 'email': email,
        if (telefono != null) 'telefono': telefono,
        if (direccion != null) 'direccion': direccion,
        if (ciudad != null) 'ciudad': ciudad,
        if (estado != null) 'estado': estado,
      };

      final response = await ApiService.put('/api/clientes/$id/', body);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Error al actualizar cliente');
      }
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }

  /// Desactivar cliente
  static Future<Map<String, dynamic>> desactivarCliente(int id) async {
    try {
      final response = await ApiService.delete('/api/clientes/$id/');

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Error al desactivar cliente');
      }
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }

  /// Obtener todos los clientes
  static Future<List<AdminCliente>> getClientes({
    String? search,
    String? estado,
    String? ciudad,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      final queryParams = <String, String>{};
      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }
      if (estado != null && estado.isNotEmpty) {
        queryParams['estado'] = estado;
      }
      if (ciudad != null && ciudad.isNotEmpty) {
        queryParams['ciudad'] = ciudad;
      }
      if (sortBy != null) {
        queryParams['sort_by'] = sortBy;
      }
      if (sortOrder != null) {
        queryParams['sort_order'] = sortOrder;
      }

      final queryString = queryParams.entries
          .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
          .join('&');
      final endpoint = '/api/clientes/${queryString.isNotEmpty ? '?$queryString' : ''}';

      final response = await ApiService.get(endpoint);

      if (response.statusCode != 200) {
        throw Exception('Error HTTP ${response.statusCode}');
      }

      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        final clientes = data['clientes'] as List? ?? [];
        return clientes.map((cliente) => AdminCliente.fromJson(cliente)).toList();
      } else {
        throw Exception(data['message'] ?? 'Error al obtener clientes');
      }
    } catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    }
  }
}


