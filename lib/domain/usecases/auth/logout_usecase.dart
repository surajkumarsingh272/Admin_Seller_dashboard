import '../../repositories/auth_repository.dart';

class LogoutUsecase {
  final AuthRepository _authRepository;

  LogoutUsecase(this._authRepository);

  Future<void> call() {
    return _authRepository.logout();
  }
}