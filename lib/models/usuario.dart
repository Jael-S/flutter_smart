class Usuario {
  final int id;
  final String nombre;
  final String? apellido;
  final String email;
  final String? telefono;
  final String rol;
  final String? direccion;
  final String? ciudad;

  Usuario({
    required this.id,
    required this.nombre,
    this.apellido,
    required this.email,
    this.telefono,
    required this.rol,
    this.direccion,
    this.ciudad,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] ?? 0,
      nombre: json['nombre'] ?? '',
      apellido: json['apellido'],
      email: json['email'] ?? '',
      telefono: json['telefono'],
      rol: json['rol'] ?? 'Cliente',
      direccion: json['direccion'],
      ciudad: json['ciudad'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'telefono': telefono,
      'rol': rol,
      'direccion': direccion,
      'ciudad': ciudad,
    };
  }

  String get nombreCompleto {
    return apellido != null ? '$nombre $apellido' : nombre;
  }

  bool get isAdmin => rol.toLowerCase() == 'administrador';
  bool get isCliente => rol.toLowerCase() == 'cliente';
}





