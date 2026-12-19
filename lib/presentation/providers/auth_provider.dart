import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/usecases/auth_use_cases.dart';

class AuthProvider extends ChangeNotifier {
  final AuthUseCases useCases;

  AppUser? user;
  bool isLoading = true;
  bool isBusy = false;
  String? errorMessage;

  bool _disposed = false;

  late final StreamSubscription<AppUser?> _subscription;

  AuthProvider(this.useCases) {
    _subscription = useCases.watchAuthState().listen(
      (currentUser) {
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

  bool get isLoggedIn {
    return user != null;
  }

  Future<bool> register(
    String displayName,
    String email,
    String password,
  ) async {
    return _runAction(() {
      return useCases.register(displayName, email, password);
    });
  }

  Future<bool> signIn(String email, String password) async {
    return _runAction(() {
      return useCases.signIn(email, password);
    });
  }

  Future<bool> signOut() async {
    return _runAction(() {
      return useCases.signOut();
    });
  }

  Future<bool> resetPassword(String email) async {
    return _runAction(() {
      return useCases.resetPassword(email);
    });
  }

  Future<bool> _runAction(Future<void> Function() action) async {
    if (isBusy) {
      return false;
    }

    isBusy = true;
    errorMessage = null;
    _notify();

    try {
      await action();
      return true;
    } on FormatException catch (error) {
      errorMessage = error.message;
      return false;
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      isBusy = false;
      _notify();
    }
  }

  void clearError() {
    errorMessage = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
