import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/usecases/auth_use_cases.dart';

// Manages authentication state and communicates changes to the UI.
// Uses ChangeNotifier to update listening widgets without setState().
class AuthProvider extends ChangeNotifier {
  final AuthUseCases useCases;

  // Stores the currently authenticated user.
  AppUser? user;

  // Indicates whether the initial authentication state is being checked.
  bool isLoading = true;

  // Indicates whether an authentication operation is in progress.
  bool isBusy = false;

  String? errorMessage;

  // Prevents notifications after the provider has been disposed.
  bool _disposed = false;

  // Maintains the subscription to authentication state changes.
  late final StreamSubscription<AppUser?> _subscription;

  AuthProvider(this.useCases) {
    // Listens for authentication and user profile changes.
    _subscription = useCases.watchAuthState().listen(
      (currentUser) {
        user = currentUser;
        isLoading = false;

        // Updates listening widgets when the authentication state changes.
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

  // Requests account registration through the authentication use cases.
  Future<bool> register(
    String displayName,
    String email,
    String password,
  ) async {
    return _runAction(() {
      return useCases.register(displayName, email, password);
    });
  }

  // Requests authentication using the provided login credentials.
  Future<bool> signIn(String email, String password) async {
    return _runAction(() {
      return useCases.signIn(email, password);
    });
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
  // Returns true when the requested operation completes successfully.
  Future<bool> _runAction(Future<void> Function() action) async {
    // Prevents multiple authentication operations from running simultaneously.
    if (isBusy) {
      return false;
    }

    // Clears previous errors and informs the UI that an operation has started.
    isBusy = true;
    errorMessage = null;
    _notify();

    try {
      await action();
      return true;
    } on FormatException catch (error) {
      // Handles input validation errors from the Domain Layer.
      errorMessage = error.message;
      return false;
    } catch (error) {
      // Removes the exception prefix before displaying the error to the user.
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      // Resets the busy state regardless of success or failure.
      isBusy = false;
      _notify();
    }
  }

  // Clears the current authentication error message.
  void clearError() {
    errorMessage = null;
    _notify();
  }

  // Safely notifies listening widgets while the provider is active.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  // Releases the authentication subscription when the provider is removed.
  @override
  void dispose() {
    _disposed = true;

    // Cancels the subscription without blocking the disposal process.
    unawaited(_subscription.cancel());

    super.dispose();
  }
}
