import '../../../../core/errors/failures.dart';
import '../../repositories/auth_repository.dart';


class RegisterAdminUsecase {
  final AuthRepository _authRepository;

  RegisterAdminUsecase(this._authRepository);

  Future<(bool, Failure?)> call(String email, String password) {
    return _authRepository.registerAdmin(email, password);
  }
}