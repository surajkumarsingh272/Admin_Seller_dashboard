import '../../../core/constants/app_constants.dart';
import '../../../core/enums/user_role.dart';
import '../../models/user_model.dart';
import '../../models/seller_profile_model.dart';
import '../../models/product_model.dart';
import 'hive_boxes.dart';

class LocalDataSource {


  Future<void> saveUser(UserModel user) async {
    await HiveBoxes.users.put(user.id, user);
  }

  UserModel? getUserByEmail(String email) {
    try {
      return HiveBoxes.users.values.firstWhere(
            (u) => u.email.toLowerCase() == email.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  UserModel? getUserById(String id) {
    return HiveBoxes.users.get(id);
  }

  bool emailExists(String email) {
    return HiveBoxes.users.values
        .any((u) => u.email.toLowerCase() == email.toLowerCase());
  }

  Future<void> saveCurrentUserId(String userId) async {
    await HiveBoxes.session.put(AppConstants.currentUserIdKey, userId);
  }

  String? getCurrentUserId() {
    return HiveBoxes.session.get(AppConstants.currentUserIdKey);
  }

  Future<void> clearSession() async {
    await HiveBoxes.session.delete(AppConstants.currentUserIdKey);
  }

  Future<void> markFirstLoginDone(String userId) async {
    final user = HiveBoxes.users.get(userId);
    if (user != null) {
      user.isFirstLogin = false;
      await user.save();
    }
  }

  List<UserModel> getAllSellers() {
    return HiveBoxes.users.values
        .where((u) => u.role == UserRole.seller.name)
        .toList();
  }

  Future<void> deactivateSeller(String sellerId) async {
    final user = HiveBoxes.users.get(sellerId);
    if (user != null) {
      user.isActive = false;
      await user.save();
    }
  }

  Future<void> saveSellerProfile(SellerProfileModel profile) async {
    await HiveBoxes.sellerProfiles.put(profile.userId, profile);
  }

  SellerProfileModel? getSellerProfile(String userId) {
    return HiveBoxes.sellerProfiles.get(userId);
  }


  Future<void> saveProduct(ProductModel product) async {
    await HiveBoxes.products.put(product.id, product);
  }

  Future<void> deleteProduct(String productId) async {
    await HiveBoxes.products.delete(productId);
  }

  List<ProductModel> getProductsBySeller(String sellerId) {
    return HiveBoxes.products.values
        .where((p) => p.sellerId == sellerId)
        .toList();
  }

  List<ProductModel> getProductsBySellerIds(List<String> sellerIds) {
    return HiveBoxes.products.values
        .where((p) => sellerIds.contains(p.sellerId))
        .toList();
  }

}