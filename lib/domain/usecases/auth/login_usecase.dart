import '../../../../core/errors/failures.dart';
import '../../entities/user_entity.dart';
import '../../repositories/auth_repository.dart';


class LoginUsecase {
  final AuthRepository _authRepository;
  LoginUsecase(this._authRepository);

  Future<(UserEntity?, Failure?)> call(String email, String password) {
    return _authRepository.login(email, password);
  }
}