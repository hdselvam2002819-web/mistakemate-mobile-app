import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/usecases/auth_use_cases.dart';

// Defines the available authentication interface modes.
enum AuthPage { login, register, resetPassword }

// Manages authentication operations and authentication interface state.
// Uses ChangeNotifier to update listening widgets without setState().
class AuthProvider extends ChangeNotifier {
  final AuthUseCases useCases;

  // Stores the currently authenticated user.
  AppUser? user;

  // Indicates whether the initial authentication state is being checked.
  bool isLoading = true;

  // Prevents multiple authentication operations from running together.
  bool isBusy = false;

  // Prevents navigation before login or registration has finished.
  bool isOpeningSession = false;

  String? errorMessage;

  // Stores the currently selected authentication interface.
  AuthPage page = AuthPage.login;

  // Controls password visibility in the authentication forms.
  bool passwordVisible = false;
  bool confirmPasswordVisible = false;

  bool _disposed = false;

  late final StreamSubscription<AppUser?> _subscription;

  AuthProvider(this.useCases) {
    // Observes authentication and user profile changes.
    _subscription = useCases.watchAuthState().listen(
      (currentUser) {
        // Returns to the login interface when the user signs out.
        if (user != null && currentUser == null) {
          page = AuthPage.login;
          passwordVisible = false;
          confirmPasswordVisible = false;
        }

        user = currentUser;
        isLoading = false;

        _notify();
      },
      onError: (Object error) {
        errorMessage = 'Unable to check authentication.';
        isLoading = false;
        _notify();
      },
    );
  }

  // Checks whether a user is currently authenticated.
  bool get isLoggedIn {
    return user != null;
  }

  // Changes the authentication interface and resets its UI state.
  void changePage(AuthPage newPage) {
    if (isBusy) {
      return;
    }

    page = newPage;
    passwordVisible = false;
    confirmPasswordVisible = false;
    errorMessage = null;

    _notify();
  }

  // Switches between visible and hidden password text.
  void togglePasswordVisibility() {
    passwordVisible = !passwordVisible;
    _notify();
  }

  // Controls visibility of the registration confirmation password.
  void toggleConfirmPasswordVisibility() {
    confirmPasswordVisible = !confirmPasswordVisible;
    _notify();
  }

  // Registers a student through the authentication use cases.
  Future<bool> register(
    String displayName,
    String email,
    String password,
  ) async {
    return _runAction(() {
      return useCases.register(displayName, email, password);
    }, opensSession: true);
  }

  // Authenticates an existing student.
  Future<bool> signIn(String email, String password) async {
    return _runAction(() {
      return useCases.signIn(email, password);
    }, opensSession: true);
  }

  // Requests the termination of the current authentication session.
  Future<bool> signOut() async {
    return _runAction(() {
      return useCases.signOut();
    });
  }

  // Requests a password reset email.
  Future<bool> resetPassword(String email) async {
    return _runAction(() {
      return useCases.resetPassword(email);
    });
  }

  // Provides common loading and error handling for authentication operations.
  Future<bool> _runAction(
    Future<void> Function() action, {
    bool opensSession = false,
  }) async {
    if (isBusy) {
      return false;
    }

    // Updates the UI before starting the authentication request.
    isBusy = true;
    isOpeningSession = opensSession;
    errorMessage = null;
    _notify();

    try {
      await action();
      return true;
    } on FormatException catch (error) {
      // Handles validation errors from the Domain Layer.
      errorMessage = error.message;
      return false;
    } catch (error) {
      // Converts exceptions into readable authentication messages.
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      // Restores the interface state after success or failure.
      isBusy = false;
      isOpeningSession = false;
      _notify();
    }
  }

  // Clears the current authentication error message.
  void clearError() {
    errorMessage = null;
    _notify();
  }

  // Prevents notifications after the provider has been disposed.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // Releases the authentication subscription.
  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
