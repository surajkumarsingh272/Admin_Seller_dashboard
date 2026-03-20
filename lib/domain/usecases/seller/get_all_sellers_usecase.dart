import '../../entities/user_entity.dart';
import '../../repositories/seller_repository.dart';

class GetAllSellersUsecase {
  final SellerRepository _sellerRepository;

  GetAllSellersUsecase(this._sellerRepository);

  Future<List<UserEntity>> call() {
    return _sellerRepository.getAllSellers();
  }
}