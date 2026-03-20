import 'package:hive_flutter/hive_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../models/user_model.dart';
import '../../models/seller_profile_model.dart';
import '../../models/product_model.dart';

class HiveBoxes {
  HiveBoxes._();

  static Box<UserModel> get users => Hive.box<UserModel>(AppConstants.usersBox);
  static Box<SellerProfileModel> get sellerProfiles =>
      Hive.box<SellerProfileModel>(AppConstants.sellerProfilesBox);
  static Box<ProductModel> get products => Hive.box<ProductModel>(AppConstants.productsBox);
  static Box get session => Hive.box(AppConstants.sessionBox);

  static Future<void> openBoxes() async {
    Hive.registerAdapter(UserModelAdapter());
    Hive.registerAdapter(SellerProfileModelAdapter());
    Hive.registerAdapter(ProductModelAdapter());

    await Hive.openBox<UserModel>(AppConstants.usersBox);
    await Hive.openBox<SellerProfileModel>(AppConstants.sellerProfilesBox);
    await Hive.openBox<ProductModel>(AppConstants.productsBox);
    await Hive.openBox(AppConstants.sessionBox);
  }
}