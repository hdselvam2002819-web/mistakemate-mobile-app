import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/mistake_provider.dart';
import 'auth_screen.dart';

// Controls application navigation according to authentication state.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // Displays a loading indicator while checking the existing session.
    if (auth.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Displays the authenticated interface after the session is ready.
    if (auth.isLoggedIn && !auth.isOpeningSession) {
      return const SignedInScreen();
    }

    // Displays the selected authentication interface.
    // The key resets the form controllers when the interface mode changes.
    return AuthScreen(key: ValueKey(auth.page), page: auth.page);
  }
}

// Temporary authenticated interface used to verify login,
// registration, logout and mistake provider integration.
class SignedInScreen extends StatelessWidget {
  const SignedInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final mistakes = context.watch<MistakeProvider>();

    String name = auth.user?.displayName ?? '';

    // Provides a default name when profile information is unavailable.
    if (name.trim().isEmpty) {
      name = 'Student';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('MistakeMate'),

        actions: [
          // Allows the authenticated user to end their session.
          IconButton(
            tooltip: 'Sign out',

            onPressed: auth.isBusy
                ? null
                : () async {
                    await auth.signOut();
                  },

            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Column(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  size: 80,
                  color: AppColors.secondary,
                ),

                const SizedBox(height: 20),

                Text(
                  'Welcome, $name!',
                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 8),

                // Displays the authenticated student's email address.
                Text(
                  auth.user?.email ?? '',
                  textAlign: TextAlign.center,

                  style: const TextStyle(color: AppColors.textSecondary),
                ),

                const SizedBox(height: 20),

                const Text('Signed in successfully'),

                const SizedBox(height: 16),

                // Verifies that the mistake provider is connected.
                Text('Mistake records: ${mistakes.mistakes.length}'),

                const SizedBox(height: 8),

                // Displays the current data synchronisation state.
                Text(mistakes.syncStatus),

                // Reports authentication or profile update errors.
                if (auth.errorMessage != null) ...[
                  const SizedBox(height: 16),

                  Text(
                    auth.errorMessage!,
                    textAlign: TextAlign.center,

                    style: const TextStyle(color: AppColors.error),
                  ),
                ],

                if (auth.isBusy) ...[
                  const SizedBox(height: 16),
                  const CircularProgressIndicator(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
