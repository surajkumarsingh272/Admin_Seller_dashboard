import 'package:flutter/foundation.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/auth/login_usecase.dart';
import '../../domain/usecases/auth/logout_usecase.dart';
import '../../domain/usecases/auth/register_admin_usecase.dart';

enum AuthStatus { idle, loading, success, error }

class AuthProvider extends ChangeNotifier {
  final LoginUsecase _loginUsecase;
  final RegisterAdminUsecase _registerAdminUsecase;
  final LogoutUsecase _logoutUsecase;

  AuthProvider({
    required LoginUsecase loginUsecase,
    required RegisterAdminUsecase registerAdminUsecase,
    required LogoutUsecase logoutUsecase,
  })  : _loginUsecase = loginUsecase,
        _registerAdminUsecase = registerAdminUsecase,
        _logoutUsecase = logoutUsecase;

  AuthStatus _status = AuthStatus.idle;
  UserEntity? _currentUser;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserEntity? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;

  Future<bool> login(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final (user, failure) = await _loginUsecase(email, password);

    if (failure != null) {
      _status = AuthStatus.error;
      _errorMessage = failure.message;
      notifyListeners();
      return false;
    }

    _currentUser = user;
    _status = AuthStatus.success;
    notifyListeners();
    return true;
  }

  Future<bool> registerAdmin(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final (success, failure) = await _registerAdminUsecase(email, password);

    if (failure != null) {
      _status = AuthStatus.error;
      _errorMessage = failure.message;
      notifyListeners();
      return false;
    }

    _status = AuthStatus.idle;
    notifyListeners();
    return success;
  }

  Future<void> logout() async {
    await _logoutUsecase();
    _currentUser = null;
    _status = AuthStatus.idle;
    notifyListeners();
  }

  void setCurrentUser(UserEntity user) {
    _currentUser = user;
    notifyListeners();
  }

  void resetStatus() {
    _status = AuthStatus.idle;
    _errorMessage = null;
    notifyListeners();
  }
}