import '../../../../core/errors/failures.dart';
import '../../repositories/seller_repository.dart';


class DeactivateSellerUsecase {
  final SellerRepository _sellerRepository;

  DeactivateSellerUsecase(this._sellerRepository);

  Future<(bool, Failure?)> call(String sellerId) {
    return _sellerRepository.deactivateSeller(sellerId);
  }
}