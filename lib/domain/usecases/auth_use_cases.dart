import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

// Handles authentication business rules and input validation.
// Uses the repository interface without depending directly on Firebase.
class AuthUseCases {
  final AuthRepository repository;

  AuthUseCases(this.repository);

  // Observes changes to the authenticated user.
  Stream<AppUser?> watchAuthState() {
    return repository.watchAuthState();
  }

  // Validates registration details before creating a student account.
  Future<void> register(
    String displayName,
    String email,
    String password,
  ) async {
    if (displayName.trim().isEmpty) {
      throw FormatException('Please enter your name.');
    }

    validateEmail(email);

    // Enforces the minimum password length for registration.
    if (password.length < 6) {
      throw FormatException('Password must contain at least 6 characters.');
    }

    // Removes unnecessary spaces from the name and email.
    await repository.register(displayName.trim(), email.trim(), password);
  }

  // Validates login credentials before requesting authentication.
  Future<void> signIn(String email, String password) async {
    validateEmail(email);

    if (password.isEmpty) {
      throw FormatException('Please enter your password.');
    }

    await repository.signIn(email.trim(), password);
  }

  // Requests the repository to end the current user session.
  Future<void> signOut() {
    return repository.signOut();
  }

  // Validates the email before requesting a password reset.
  Future<void> resetPassword(String email) async {
    validateEmail(email);
    await repository.resetPassword(email.trim());
  }

  // Performs basic email format validation.
  // Additional email validation is handled by the authentication service.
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
