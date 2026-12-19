// Represents an authenticated student within the application.
// Keeps user information independent of Firebase Authentication.
class AppUser {
  final String uid;
  final String email;
  final String displayName;

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
  });
}
