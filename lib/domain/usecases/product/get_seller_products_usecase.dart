import '../../entities/product_entity.dart';
import '../../repositories/product_repository.dart';

class GetSellerProductsUsecase {
  final ProductRepository _productRepository;

  GetSellerProductsUsecase(this._productRepository);

  Future<List<ProductEntity>> call(String sellerId) {
    return _productRepository.getProductsBySeller(sellerId);
  }
}