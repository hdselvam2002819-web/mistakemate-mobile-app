import '../entities/app_user.dart';

abstract class AuthRepository {
  Stream<AppUser?> watchAuthState();

  Future<void> register(String displayName, String email, String password);

  Future<void> signIn(String email, String password);

  Future<void> signOut();

  Future<void> resetPassword(String email);
}
