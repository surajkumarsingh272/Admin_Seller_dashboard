import '../../../core/errors/failures.dart';
import '../entities/product_entity.dart';


abstract class ProductRepository {
  Future<(bool, Failure?)> createProduct(ProductEntity product);
  Future<(bool, Failure?)> updateProduct(ProductEntity product);
  Future<(bool, Failure?)> deleteProduct(String productId);
  Future<List<ProductEntity>> getProductsBySeller(String sellerId);
  Future<List<ProductEntity>> getAllActiveProducts(List<String> activeSellerIds);
}