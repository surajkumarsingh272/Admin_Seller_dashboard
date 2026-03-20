import '../../../../core/errors/failures.dart';
import '../../repositories/product_repository.dart';


class DeleteProductUsecase {
  final ProductRepository _productRepository;

  DeleteProductUsecase(this._productRepository);

  Future<(bool, Failure?)> call(String productId) {
    return _productRepository.deleteProduct(productId);
  }
}