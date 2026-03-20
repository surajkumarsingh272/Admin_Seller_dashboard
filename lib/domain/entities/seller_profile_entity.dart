class SellerProfileEntity {
  final String userId;
  final String shopName;
  final String address;
  final String? profilePhotoPath;

  const SellerProfileEntity({
    required this.userId,
    required this.shopName,
    required this.address,
    this.profilePhotoPath,
  });
}