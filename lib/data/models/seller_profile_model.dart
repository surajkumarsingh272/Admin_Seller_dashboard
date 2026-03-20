import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../../domain/entities/seller_profile_entity.dart';
part 'seller_profile_model.g.dart';

@HiveType(typeId: AppConstants.sellerProfileModelTypeId)
class SellerProfileModel extends HiveObject {
  @HiveField(0)
  final String userId;
  @HiveField(1)
  final String shopName;
  @HiveField(2)
  final String address;
  @HiveField(3)
  final String? profilePhotoPath;

  SellerProfileModel({
    required this.userId,
    required this.shopName,
    required this.address,
    this.profilePhotoPath,
  });

  factory SellerProfileModel.fromEntity(SellerProfileEntity entity) {
    return SellerProfileModel(
      userId: entity.userId,
      shopName: entity.shopName,
      address: entity.address,
      profilePhotoPath: entity.profilePhotoPath,
    );
  }

  SellerProfileEntity toEntity() {
    return SellerProfileEntity(
      userId: userId,
      shopName: shopName,
      address: address,
      profilePhotoPath: profilePhotoPath,
    );
  }
}
