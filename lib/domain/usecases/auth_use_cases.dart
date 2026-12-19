import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class AuthUseCases {
  final AuthRepository repository;

  AuthUseCases(this.repository);

  Stream<AppUser?> watchAuthState() {
    return repository.watchAuthState();
  }

  Future<void> register(
    String displayName,
    String email,
    String password,
  ) async {
    if (displayName.trim().isEmpty) {
      throw FormatException('Please enter your name.');
    }

    validateEmail(email);

    if (password.length < 6) {
      throw FormatException('Password must contain at least 6 characters.');
    }

    await repository.register(displayName.trim(), email.trim(), password);
  }

  Future<void> signIn(String email, String password) async {
    validateEmail(email);

    if (password.isEmpty) {
      throw FormatException('Please enter your password.');
    }

    await repository.signIn(email.trim(), password);
  }

  Future<void> signOut() {
    return repository.signOut();
  }

  Future<void> resetPassword(String email) async {
    validateEmail(email);

    await repository.resetPassword(email.trim());
  }

  void validateEmail(String email) {
    email = email.trim();

    if (email.isEmpty ||
        !email.contains('@') ||
        !email.contains('.') ||
        email.contains(' ')) {
      throw FormatException('Please enter a valid email address.');
    }
  }
}
