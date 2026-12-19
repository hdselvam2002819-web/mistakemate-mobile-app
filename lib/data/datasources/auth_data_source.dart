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

    // Saves the student's name after the account has been created.
    if (user != null) {
      try {
        await user.updateDisplayName(displayName);
      } on FirebaseAuthException {
        // Reports partial registration failure accurately because
        // the authentication account has already been created.
        throw Exception(
          'Your account was created, but your name could not be saved.',
        );
      }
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
