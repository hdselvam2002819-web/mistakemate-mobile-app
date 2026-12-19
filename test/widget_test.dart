import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:mistakemate/main.dart';
import 'package:mistakemate/domain/entities/app_user.dart';
import 'package:mistakemate/domain/repositories/auth_repository.dart';
import 'package:mistakemate/domain/usecases/auth_use_cases.dart';
import 'package:mistakemate/presentation/providers/auth_provider.dart';

// Provides a test implementation of the authentication repository.
// Allows widget testing without connecting to Firebase Authentication.
class TestAuthRepository implements AuthRepository {
  @override
  Stream<AppUser?> watchAuthState() {
    // Simulates an unauthenticated user to display the login screen.
    return Stream<AppUser?>.value(null);
  }

  // The following authentication operations are not required for this test.
  // UnimplementedError detects unexpected calls to these operations.

  @override
  Future<void> register(
    String displayName,
    String email,
    String password,
  ) async {
    throw UnimplementedError();
  }

  @override
  Future<void> signIn(String email, String password) async {
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {
    throw UnimplementedError();
  }

  @override
  Future<void> resetPassword(String email) async {
    throw UnimplementedError();
  }
}

// Contains widget tests for the application's authentication interface.
void main() {
  // Verifies the login interface and validation of empty input fields.
  testWidgets('Login screen and empty field validation', (
    WidgetTester tester,
  ) async {
    // Builds the application using the test authentication repository.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (context) {
          return AuthProvider(AuthUseCases(TestAuthRepository()));
        },
        child: const MistakeMateApp(),
      ),
    );

    // Waits for authentication state updates and widget rendering.
    await tester.pumpAndSettle();

    // Verifies that the expected login interface elements are displayed.
    expect(find.text('MistakeMate'), findsOneWidget);
    expect(find.text('Welcome back!'), findsOneWidget);
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    // Locates the sign-in button.
    final signInButton = find.widgetWithText(FilledButton, 'Sign in');

    // Simulates pressing the sign-in button without entering credentials.
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();

    // Verifies that the email validation message is displayed.
    expect(find.text('Please enter your email.'), findsOneWidget);

    // Verifies that the password validation message is displayed.
    expect(find.text('Please enter your password.'), findsOneWidget);
  });
}
