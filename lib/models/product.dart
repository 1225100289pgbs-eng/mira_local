class Product {
  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.photo,
    this.available = true,
    this.spec = '',
  });

  final String id;
  String name;
  double price;

  /// Fotografía del producto (texto con la imagen guardada o descripción).
  String photo;
  bool available;

  /// Especificaciones del producto (medidas, ingredientes, materiales...).
  String spec;
}