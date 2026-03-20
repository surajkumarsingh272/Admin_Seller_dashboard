import 'package:uuid/uuid.dart';
import '../../core/enums/user_role.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local/local_data_source.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final LocalDataSource _localDataSource;
  final Uuid _uuid;

  AuthRepositoryImpl(this._localDataSource) : _uuid = const Uuid();

  @override
  Future<(UserEntity?, Failure?)> login(String email, String password) async {
    try {
      final user = _localDataSource.getUserByEmail(email);
      if (user == null || user.password != password) {
        return (null, const InvalidCredentialsFailure());
      }
      if (!user.isActive) {
        return (null, const DeactivatedAccountFailure());
      }
      await _localDataSource.saveCurrentUserId(user.id);
      return (user.toEntity(), null);
    } catch (_) {
      return (null, const UnknownFailure());
    }
  }

  @override
  Future<(bool, Failure?)> registerAdmin(String email, String password) async {
    try {
      if (_localDataSource.emailExists(email)) {
        return (false, const UserAlreadyExistsFailure());
      }
      final user = UserModel(
        id: _uuid.v4(),
        email: email,
        password: password,
        role: UserRole.admin.name,
        isActive: true,
        isFirstLogin: false,
      );
      await _localDataSource.saveUser(user);
      return (true, null);
    } catch (_) {
      return (false, const UnknownFailure());
    }
  }

  @override
  Future<void> logout() async {
    await _localDataSource.clearSession();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final userId = _localDataSource.getCurrentUserId();
    if (userId == null) return null;
    final user = _localDataSource.getUserById(userId);
    return user?.toEntity();
  }
}