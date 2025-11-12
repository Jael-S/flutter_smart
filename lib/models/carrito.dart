import 'item_carrito.dart';

class Carrito {
  final int carritoId;
  final int totalItems;
  final double totalPrecio;
  final List<ItemCarrito> items;

  Carrito({
    required this.carritoId,
    required this.totalItems,
    required this.totalPrecio,
    required this.items,
  });

  factory Carrito.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List? ?? [];
    return Carrito(
      carritoId: json['carrito_id'] ?? 0,
      totalItems: json['total_items'] ?? 0,
      totalPrecio: (json['total_precio'] ?? 0).toDouble(),
      items: itemsJson.map((item) => ItemCarrito.fromJson(item)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'carrito_id': carritoId,
      'total_items': totalItems,
      'total_precio': totalPrecio,
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}



