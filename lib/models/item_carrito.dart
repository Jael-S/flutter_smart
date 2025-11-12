class ItemCarrito {
  final int id;
  final int productoId;
  final String productoNombre;
  final String? productoImagen;
  final int cantidad;
  final double precioUnitario;
  final double subtotal;

  ItemCarrito({
    required this.id,
    required this.productoId,
    required this.productoNombre,
    this.productoImagen,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
  });

  factory ItemCarrito.fromJson(Map<String, dynamic> json) {
    return ItemCarrito(
      id: json['id'] ?? json['id_item'] ?? 0,
      productoId: json['producto_id'] ?? 0,
      productoNombre: json['producto_nombre'] ?? '',
      productoImagen: json['producto_imagen'],
      cantidad: json['cantidad'] ?? 0,
      precioUnitario: (json['precio_unitario'] ?? 0).toDouble(),
      subtotal: (json['subtotal'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'producto_id': productoId,
      'producto_nombre': productoNombre,
      'producto_imagen': productoImagen,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'subtotal': subtotal,
    };
  }
}



