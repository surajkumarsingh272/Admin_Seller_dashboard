import '../../../../core/errors/failures.dart';
import '../../entities/product_entity.dart';
import '../../repositories/product_repository.dart';


class CreateProductUsecase {
  final ProductRepository _productRepository;

  CreateProductUsecase(this._productRepository);

  Future<(bool, Failure?)> call(ProductEntity product) {
    return _productRepository.createProduct(product);
  }
}