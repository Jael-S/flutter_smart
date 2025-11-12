class Producto {
  final int id;
  final String nombre;
  final String descripcion;
  final double precio;
  final int stock;
  final String? imagen;
  final String? categoria;
  final String? marca;
  final String? proveedor;
  final bool estado;

  Producto({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.stock,
    this.imagen,
    this.categoria,
    this.marca,
    this.proveedor,
    required this.estado,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'] ?? 0,
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'] ?? '',
      precio: (json['precio'] ?? 0).toDouble(),
      stock: json['stock'] ?? 0,
      imagen: json['imagen'],
      categoria: json['categoria'],
      marca: json['marca'],
      proveedor: json['proveedor'],
      estado: json['estado'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'stock': stock,
      'imagen': imagen,
      'categoria': categoria,
      'marca': marca,
      'proveedor': proveedor,
      'estado': estado,
    };
  }
}





