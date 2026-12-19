import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_data_source.dart';

// Implements the authentication repository defined in the Domain Layer.
// Connects authentication use cases to the Firebase data source.
class AuthRepositoryImpl implements AuthRepository {
  final AuthDataSource dataSource;

  AuthRepositoryImpl(this.dataSource);

  // Converts Firebase authentication updates into domain user entities.
  @override
  Stream<AppUser?> watchAuthState() async* {
    await for (User? user in dataSource.watchAuthState()) {
      // A null user indicates that no user is currently signed in.
      if (user == null) {
        yield null;
      } else {
        // Converts the Firebase User into the application's AppUser entity.
        // Empty strings are used if optional profile details are unavailable.
        yield AppUser(
          uid: user.uid,
          email: user.email ?? '',
          displayName: user.displayName ?? '',
        );
      }
    }
  }

  // Registers a new student and handles Firebase registration errors.
  @override
  Future<void> register(
    String displayName,
    String email,
    String password,
  ) async {
    try {
      await dataSource.register(displayName, email, password);
    } on FirebaseAuthException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

  // Authenticates an existing student and handles login errors.
  @override
  Future<void> signIn(String email, String password) async {
    try {
      await dataSource.signIn(email, password);
    } on FirebaseAuthException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

  // Signs out the current user and handles authentication errors.
  @override
  Future<void> signOut() async {
    try {
      await dataSource.signOut();
    } on FirebaseAuthException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

  // Requests a password reset email for the provided email address.
  @override
  Future<void> resetPassword(String email) async {
    try {
      await dataSource.resetPassword(email);
    } on FirebaseAuthException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

  // Converts technical Firebase error codes into user-friendly messages.
  String getErrorMessage(String code) {
    if (code == 'invalid-email') {
      return 'Please enter a valid email address.';
    } else if (code == 'email-already-in-use') {
      return 'An account already exists with this email.';
    } else if (code == 'weak-password') {
      return 'Please choose a stronger password.';
    } else if (code == 'invalid-credential' ||
        code == 'user-not-found' ||
        code == 'wrong-password') {
      return 'Incorrect email or password.';
    } else if (code == 'network-request-failed') {
      return 'Please check your internet connection.';
    } else if (code == 'too-many-requests') {
      return 'Too many attempts. Please try again later.';
    } else if (code == 'user-disabled') {
      return 'This account has been disabled.';
    } else {
      // Provides a general message for other authentication errors.
      return 'Authentication failed. Please try again.';
    }
  }
}
