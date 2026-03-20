class ProductEntity {
  final String id;
  final String sellerId;
  final String title;
  final double price;
  final int stock;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProductEntity({
    required this.id,
    required this.sellerId,
    required this.title,
    required this.price,
    required this.stock,
    required this.createdAt,
    required this.updatedAt,
  });
}