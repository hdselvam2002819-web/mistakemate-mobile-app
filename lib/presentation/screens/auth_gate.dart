import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/navigation_provider.dart';

import 'auth_screen.dart';
import 'main_screen.dart';

// Controls application navigation according to authentication state.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    // Observes changes to the student's authentication session.
    final auth = context.watch<AuthProvider>();

    // Displays a loading indicator while checking the existing session.
    if (auth.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Opens the main application after authentication has completed.
    if (auth.isLoggedIn && !auth.isOpeningSession) {
      return ChangeNotifierProvider(
        // Creates separate navigation state for each authenticated user.
        key: ValueKey(auth.user!.uid),

        create: (context) {
          return NavigationProvider();
        },

        child: const MainScreen(),
      );
    }

    // Displays the selected authentication interface.
    // The key resets the form controllers when the interface mode changes.
    return AuthScreen(key: ValueKey(auth.page), page: auth.page);
  }
}
