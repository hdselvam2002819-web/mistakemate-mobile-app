import '../entities/app_user.dart';

// Defines the authentication operations required by the application.
// Allows the Domain Layer to work independently of Firebase Authentication.
abstract class AuthRepository {
  // Observes changes to the current user's authentication state.
  Stream<AppUser?> watchAuthState();

  // Creates a new student account.
  Future<void> register(String displayName, String email, String password);

  // Authenticates an existing user.
  Future<void> signIn(String email, String password);

  // Ends the current authentication session.
  Future<void> signOut();

  // Requests a password reset email.
  Future<void> resetPassword(String email);
}
