import '../../../../core/errors/failures.dart';
import '../../repositories/seller_repository.dart';


class CreateSellerUsecase {
  final SellerRepository _sellerRepository;

  CreateSellerUsecase(this._sellerRepository);

  Future<(bool, Failure?)> call(String email, String password) {
    return _sellerRepository.createSeller(email, password);
  }
}