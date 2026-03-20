abstract class Failure {
  final String message;
  const Failure(this.message);
}

class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure() : super('Invalid email or password.');
}

class UserAlreadyExistsFailure extends Failure {
  const UserAlreadyExistsFailure() : super('A user with this email already exists.');
}

class DeactivatedAccountFailure extends Failure {
  const DeactivatedAccountFailure() : super('Your account has been deactivated. Contact admin.');
}

class UnknownFailure extends Failure {
  const UnknownFailure() : super('An unexpected error occurred.');
}

class ValidationFailure extends Failure {
  const ValidationFailure(String message) : super(message);
}