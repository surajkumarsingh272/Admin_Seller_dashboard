import '../../../core/enums/user_role.dart';


class UserEntity {
  final String id;
  final String email;
  final String password;
  final UserRole role;
  final bool isActive;
  final bool isFirstLogin;

  const UserEntity({
    required this.id,
    required this.email,
    required this.password,
    required this.role,
    required this.isActive,
    required this.isFirstLogin,
  });
}