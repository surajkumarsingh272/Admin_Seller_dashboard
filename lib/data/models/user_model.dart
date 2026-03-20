import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';
import '../../core/enums/user_role.dart';
import '../../domain/entities/user_entity.dart';
part 'user_model.g.dart';

@HiveType(typeId: AppConstants.userModelTypeId)
class UserModel extends HiveObject {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String email;
  @HiveField(2)
  final String password;
  @HiveField(3)
  final String role;
  @HiveField(4)
  bool isActive;
  @HiveField(5)
  bool isFirstLogin;

  UserModel({
    required this.id,
    required this.email,
    required this.password,
    required this.role,
    required this.isActive,
    required this.isFirstLogin,
  });

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      email: entity.email,
      password: entity.password,
      role: entity.role.name,
      isActive: entity.isActive,
      isFirstLogin: entity.isFirstLogin,
    );
  }

  UserEntity toEntity() {
    return UserEntity(
      id: id,
      email: email,
      password: password,
      role: UserRole.values.firstWhere((r) => r.name == role),
      isActive: isActive,
      isFirstLogin: isFirstLogin,
    );
  }
}
