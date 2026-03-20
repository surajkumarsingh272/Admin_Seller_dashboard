import '../../../core/errors/failures.dart';
import '../entities/user_entity.dart';
import '../entities/seller_profile_entity.dart';


abstract class SellerRepository {
  Future<(bool, Failure?)> createSeller(String email, String password);
  Future<List<UserEntity>> getAllSellers();
  Future<(bool, Failure?)> deactivateSeller(String sellerId);
  Future<(bool, Failure?)> saveSellerProfile(SellerProfileEntity profile);
  Future<SellerProfileEntity?> getSellerProfile(String userId);

}
