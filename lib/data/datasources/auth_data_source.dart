import 'package:firebase_auth/firebase_auth.dart';

// Handles direct communication with Firebase Authentication.
class AuthDataSource {
  final FirebaseAuth firebaseAuth;

  AuthDataSource(this.firebaseAuth);

  // Listens for authentication state and user profile changes.
  Stream<User?> watchAuthState() {
    return firebaseAuth.userChanges();
  }

  // Creates a new student account using an email and password.
  Future<void> register(
    String displayName,
    String email,
    String password,
  ) async {
    UserCredential credential = await firebaseAuth
        .createUserWithEmailAndPassword(email: email, password: password);

    User? user = credential.user;

    // Saves the student's name in the Firebase user profile.
    if (user != null) {
      await user.updateDisplayName(displayName);
    }
  }

  // Authenticates an existing user using their login credentials.
  Future<void> signIn(String email, String password) async {
    await firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Ends the current user's authentication session.
  Future<void> signOut() async {
    await firebaseAuth.signOut();
  }

  // Sends a password reset email through Firebase Authentication.
  Future<void> resetPassword(String email) async {
    await firebaseAuth.sendPasswordResetEmail(email: email);
  }
}
