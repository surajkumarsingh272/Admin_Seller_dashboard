import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/product_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../../domain/usecases/product/create_product_usecase.dart';
import '../../domain/usecases/product/delete_product_usecase.dart';
import '../../domain/usecases/product/get_seller_products_usecase.dart';
import '../../domain/usecases/product/update_product_usecase.dart';

enum ProductStatus { idle, loading, success, error }

class ProductProvider extends ChangeNotifier {
  final CreateProductUsecase _createProductUsecase;
  final UpdateProductUsecase _updateProductUsecase;
  final DeleteProductUsecase _deleteProductUsecase;
  final GetSellerProductsUsecase _getSellerProductsUsecase;
  final ProductRepository _productRepository;
  final Uuid _uuid;

  ProductProvider({
    required CreateProductUsecase createProductUsecase,
    required UpdateProductUsecase updateProductUsecase,
    required DeleteProductUsecase deleteProductUsecase,
    required GetSellerProductsUsecase getSellerProductsUsecase,
    required ProductRepository productRepository,
  })  : _createProductUsecase = createProductUsecase,
        _updateProductUsecase = updateProductUsecase,
        _deleteProductUsecase = deleteProductUsecase,
        _getSellerProductsUsecase = getSellerProductsUsecase,
        _productRepository = productRepository,
        _uuid = const Uuid();

  ProductStatus _status = ProductStatus.idle;
  List<ProductEntity> _products = [];
  List<ProductEntity> _allActiveProducts = [];
  String? _errorMessage;

  ProductStatus get status => _status;
  List<ProductEntity> get products => _products;
  List<ProductEntity> get allActiveProducts => _allActiveProducts;
  String? get errorMessage => _errorMessage;

  Future<void> loadSellerProducts(String sellerId) async {
    _status = ProductStatus.loading;
    notifyListeners();
    try {
      _products = await _getSellerProductsUsecase(sellerId);
      _status = ProductStatus.success;
    } catch (_) {
      _status = ProductStatus.error;
      _errorMessage = 'Failed to load products.';
    }
    notifyListeners();
  }

  Future<void> loadAllActiveProducts(List<UserEntity> activeSellers) async {
    _status = ProductStatus.loading;
    notifyListeners();
    try {
      final activeIds = activeSellers.where((s) => s.isActive).map((s) => s.id).toList();
      _allActiveProducts = await _productRepository.getAllActiveProducts(activeIds);
      _status = ProductStatus.success;
    } catch (_) {
      _status = ProductStatus.error;
      _errorMessage = 'Failed to load products.';
    }
    notifyListeners();
  }

  Future<bool> createProduct({
    required String sellerId,
    required String title,
    required double price,
    required int stock,
  }) async {
    final now = DateTime.now();
    final product = ProductEntity(
      id: _uuid.v4(),
      sellerId: sellerId,
      title: title,
      price: price,
      stock: stock,
      createdAt: now,
      updatedAt: now,
    );
    final (success, _) = await _createProductUsecase(product);
    if (success) await loadSellerProducts(sellerId);
    return success;
  }

  Future<bool> updateProduct(ProductEntity existing, {
    required String title,
    required double price,
    required int stock,
  }) async {
    final updated = ProductEntity(
      id: existing.id,
      sellerId: existing.sellerId,
      title: title,
      price: price,
      stock: stock,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now(),
    );
    final (success, _) = await _updateProductUsecase(updated);
    if (success) await loadSellerProducts(existing.sellerId);
    return success;
  }

  Future<bool> deleteProduct(String productId, String sellerId) async {
    final (success, _) = await _deleteProductUsecase(productId);
    if (success) await loadSellerProducts(sellerId);
    return success;
  }
}