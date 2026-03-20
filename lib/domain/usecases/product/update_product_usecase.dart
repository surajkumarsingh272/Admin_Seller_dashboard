import '../../../../core/errors/failures.dart';
import '../../entities/product_entity.dart';
import '../../repositories/product_repository.dart';


class UpdateProductUsecase {
  final ProductRepository _productRepository;

  UpdateProductUsecase(this._productRepository);

  Future<(bool, Failure?)> call(ProductEntity product) {
    return _productRepository.updateProduct(product);
  }
}