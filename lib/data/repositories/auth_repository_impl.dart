import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthDataSource dataSource;

  AuthRepositoryImpl(this.dataSource);

  @override
  Stream<AppUser?> watchAuthState() async* {
    await for (User? user in dataSource.watchAuthState()) {
      if (user == null) {
        yield null;
      } else {
        yield AppUser(
          uid: user.uid,
          email: user.email ?? '',
          displayName: user.displayName ?? '',
        );
      }
    }
  }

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

  @override
  Future<void> signIn(String email, String password) async {
    try {
      await dataSource.signIn(email, password);
    } on FirebaseAuthException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await dataSource.signOut();
    } on FirebaseAuthException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await dataSource.resetPassword(email);
    } on FirebaseAuthException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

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
      return 'Authentication failed. Please try again.';
    }
  }
}
