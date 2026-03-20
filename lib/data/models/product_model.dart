import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/product_entity.dart';
part 'product_model.g.dart';

@HiveType(typeId: AppConstants.productModelTypeId)
class ProductModel extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String sellerId;
  @HiveField(2)
  final String title;
  @HiveField(3)
  final double price;
  @HiveField(4)
  final int stock;
  @HiveField(5)
  final DateTime createdAt;
  @HiveField(6)
  DateTime updatedAt;

  ProductModel({
    required this.id,
    required this.sellerId,
    required this.title,
    required this.price,
    required this.stock,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProductModel.fromEntity(ProductEntity entity) {
    return ProductModel(
      id: entity.id,
      sellerId: entity.sellerId,
      title: entity.title,
      price: entity.price,
      stock: entity.stock,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  ProductEntity toEntity() {
    return ProductEntity(
      id: id,
      sellerId: sellerId,
      title: title,
      price: price,
      stock: stock,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
