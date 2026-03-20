import '../../core/errors/failures.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/local/local_data_source.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  final LocalDataSource _localDataSource;

  ProductRepositoryImpl(this._localDataSource);

  @override
  Future<(bool, Failure?)> createProduct(ProductEntity product) async {
    try {
      final model = ProductModel.fromEntity(product);
      await _localDataSource.saveProduct(model);
      return (true, null);
    } catch (_) {
      return (false, const UnknownFailure());
    }
  }

  @override
  Future<(bool, Failure?)> updateProduct(ProductEntity product) async {
    try {
      final model = ProductModel.fromEntity(product);
      await _localDataSource.saveProduct(model);
      return (true, null);
    } catch (_) {
      return (false, const UnknownFailure());
    }
  }

  @override
  Future<(bool, Failure?)> deleteProduct(String productId) async {
    try {
      await _localDataSource.deleteProduct(productId);
      return (true, null);
    } catch (_) {
      return (false, const UnknownFailure());
    }
  }

  @override
  Future<List<ProductEntity>> getProductsBySeller(String sellerId) async {
    return _localDataSource
        .getProductsBySeller(sellerId)
        .map((p) => p.toEntity())
        .toList();
  }

  @override
  Future<List<ProductEntity>> getAllActiveProducts(List<String> activeSellerIds) async {
    return _localDataSource
        .getProductsBySellerIds(activeSellerIds)
        .map((p) => p.toEntity())
        .toList();
  }
}