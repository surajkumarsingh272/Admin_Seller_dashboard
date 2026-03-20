import 'package:uuid/uuid.dart';
import '../../core/enums/user_role.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/seller_profile_entity.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/seller_repository.dart';
import '../datasources/local/local_data_source.dart';
import '../models/seller_profile_model.dart';
import '../models/user_model.dart';

class SellerRepositoryImpl implements SellerRepository {
  final LocalDataSource _localDataSource;
  final Uuid _uuid;

  SellerRepositoryImpl(this._localDataSource) : _uuid = const Uuid();

  @override
  Future<(bool, Failure?)> createSeller(String email, String password) async {
    try {
      if (_localDataSource.emailExists(email)) {
        return (false, const UserAlreadyExistsFailure());
      }
      final user = UserModel(
        id: _uuid.v4(),
        email: email,
        password: password,
        role: UserRole.seller.name,
        isActive: true,
        isFirstLogin: true,
      );
      await _localDataSource.saveUser(user);
      return (true, null);
    } catch (_) {
      return (false, const UnknownFailure());
    }
  }

  @override
  Future<List<UserEntity>> getAllSellers() async {
    return _localDataSource.getAllSellers().map((u) => u.toEntity()).toList();
  }

  @override
  Future<(bool, Failure?)> deactivateSeller(String sellerId) async {
    try {
      await _localDataSource.deactivateSeller(sellerId);
      return (true, null);
    } catch (_) {
      return (false, const UnknownFailure());
    }
  }

  @override
  Future<(bool, Failure?)> saveSellerProfile(SellerProfileEntity profile) async {
    try {
      final model = SellerProfileModel.fromEntity(profile);
      await _localDataSource.saveSellerProfile(model);
      await _localDataSource.markFirstLoginDone(profile.userId);
      return (true, null);
    } catch (_) {
      return (false, const UnknownFailure());
    }
  }

  @override
  Future<SellerProfileEntity?> getSellerProfile(String userId) async {
    return _localDataSource.getSellerProfile(userId)?.toEntity();
  }


}