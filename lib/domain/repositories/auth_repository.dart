import '../../../core/errors/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<(UserEntity?, Failure?)> login(String email, String password);
  Future<(bool, Failure?)> registerAdmin(String email, String password);
  Future<void> logout();
  Future<UserEntity?> getCurrentUser();
}