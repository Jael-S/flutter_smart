import 'dart:convert';
import 'package:flutter_smart/models/product.dart';
import 'package:flutter_smart/services/api_client.dart';

class ProductService {
  final _api = ApiClient.instance;

  Future<List<Product>> listPublic({String? q}) async {
    final res = await _api.get('/api/productos/', query: {
      if (q != null && q.isNotEmpty) 'q': q,
      'order': 'nombre',
      'page_size': '20',
    });
    final data = json.decode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    if (res.statusCode == 200 && data['success'] == true) {
      final List items = data['items'] as List;
      return items.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception(data['message'] ?? 'Error al obtener productos');
  }
}
