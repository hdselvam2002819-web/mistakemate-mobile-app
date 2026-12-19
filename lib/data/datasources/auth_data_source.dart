import 'package:firebase_auth/firebase_auth.dart';

class AuthDataSource {
  final FirebaseAuth firebaseAuth;

  AuthDataSource(this.firebaseAuth);

  Stream<User?> watchAuthState() {
    return firebaseAuth.userChanges();
  }

  Future<void> register(
    String displayName,
    String email,
    String password,
  ) async {
    UserCredential credential = await firebaseAuth
        .createUserWithEmailAndPassword(email: email, password: password);

    User? user = credential.user;

    if (user != null) {
      await user.updateDisplayName(displayName);
    }
  }

  Future<void> signIn(String email, String password) async {
    await firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await firebaseAuth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await firebaseAuth.sendPasswordResetEmail(email: email);
  }
}
