/// Un producto. Es lo mismo que cada objeto JSON que envía y recibe la API.
class Producto {
  /// Lo asigna la API al crear; es null mientras el producto es nuevo.
  final int? id;
  final String nombre;
  final String descripcion;
  final double precio;
  final int stock;

  const Producto({
    this.id,
    required this.nombre,
    this.descripcion = '',
    required this.precio,
    required this.stock,
  });

  /// De objeto a JSON: es el cuerpo de las peticiones POST y PUT.
  /// No lleva el id: ese va en la dirección (/productos/3).
  Map<String, Object?> toJson() => {
    'nombre': nombre,
    'descripcion': descripcion,
    'precio': precio,
    'stock': stock,
  };

  /// De JSON a objeto: así llega cada producto en las respuestas de la API.
  factory Producto.fromJson(Map<String, dynamic> json) => Producto(
    id: json['id'] as int,
    nombre: json['nombre'] as String,
    descripcion: (json['descripcion'] as String?) ?? '',
    precio: (json['precio'] as num).toDouble(),
    stock: json['stock'] as int,
  );
}
