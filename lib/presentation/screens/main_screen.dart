import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';

import '../providers/auth_provider.dart';
import '../providers/mistake_provider.dart';
import '../providers/navigation_provider.dart';

import 'dashboard_screen.dart';

// Provides the common layout and navigation for authenticated students.
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Observes navigation, authentication and mistake record changes.
    final navigation = context.watch<NavigationProvider>();
    final auth = context.watch<AuthProvider>();
    final mistakes = context.watch<MistakeProvider>();

    // Defines the application bar title for each destination.
    final List<String> titles = [
      'MistakeMate',
      'Mistake library',
      'Smart revision',
      'Learning progress',
    ];

    // Defines the interface displayed for each navigation destination.
    final List<Widget> screens = [
      DashboardScreen(syncStatusBar: _syncStatusBar(mistakes)),

      // Temporary interfaces replaced during the following phases.
      const _PlaceholderScreen(
        icon: Icons.menu_book_outlined,
        title: 'Mistake library',
        description: 'Your recorded learning mistakes will appear here.',
      ),

      const _PlaceholderScreen(
        icon: Icons.track_changes,
        title: 'Smart revision',
        description: 'Your revision recommendations will appear here.',
      ),

      const _PlaceholderScreen(
        icon: Icons.show_chart,
        title: 'Learning progress',
        description: 'Your learning progress will appear here.',
      ),
    ];

    return Scaffold(
      // Provides the common application header.
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,

        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),

        title: Text(
          titles[navigation.selectedIndex],
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),

        // Uses the same application icon as the authentication interfaces.
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: Icon(
              Icons.school_outlined,
              color: AppColors.primary,
              size: 32,
            ),
          ),
        ],
      ),

      body: SafeArea(
        top: false,
        bottom: false,

        child: Column(
          children: [
            // Displays the logout option only on the Home dashboard.
            if (navigation.selectedIndex == 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),

                child: Align(
                  alignment: Alignment.centerRight,

                  child: OutlinedButton.icon(
                    onPressed: auth.isBusy
                        ? null
                        : () {
                            _confirmSignOut(context);
                          },

                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                    ),

                    icon: const Icon(Icons.logout, size: 18),

                    label: const Text('Logout'),
                  ),
                ),
              ),

            // Displays synchronisation information on other destinations.
            // The dashboard displays this information below its greeting.
            if (navigation.selectedIndex != 0)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: _syncStatusBar(mistakes),
              ),

            // Displays authentication errors, including logout failures.
            if (auth.errorMessage != null)
              _errorBanner(
                message: auth.errorMessage!,
                onDismiss: auth.clearError,
              ),

            // Displays errors that occur while loading mistake records.
            if (mistakes.loadError != null)
              _errorBanner(message: mistakes.loadError!),

            // Displays errors from asynchronous write operations.
            if (mistakes.writeError != null)
              _errorBanner(
                message: mistakes.writeError!,
                onDismiss: mistakes.clearWriteError,
              ),

            // Indicates that an authentication operation is in progress.
            if (auth.isBusy) const LinearProgressIndicator(),

            // Displays the selected interface within the common layout.
            Expanded(child: screens[navigation.selectedIndex]),
          ],
        ),
      ),

      // Updates the selected destination through NavigationProvider.
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),

        child: NavigationBar(
          selectedIndex: navigation.selectedIndex,
          backgroundColor: AppColors.surface,
          indicatorColor: const Color(0xFFE5DFFF),

          onDestinationSelected: navigation.selectPage,

          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),

            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Library',
            ),

            NavigationDestination(
              icon: Icon(Icons.track_changes_outlined),
              selectedIcon: Icon(Icons.track_changes),
              label: 'Revision',
            ),

            NavigationDestination(
              icon: Icon(Icons.show_chart),
              selectedIcon: Icon(Icons.show_chart),
              label: 'Progress',
            ),
          ],
        ),
      ),
    );
  }

  // Displays the synchronisation state obtained from MistakeProvider.
  Widget _syncStatusBar(MistakeProvider mistakes) {
    String status = mistakes.syncStatus;

    Color colour = AppColors.textSecondary;
    IconData icon = Icons.sync;

    if (status == 'All changes synced') {
      colour = AppColors.secondary;
      icon = Icons.cloud_done_outlined;
    } else if (status == 'Sync error') {
      colour = AppColors.error;
      icon = Icons.error_outline;
    } else if (status == 'Changes pending' ||
        status == 'Checking pending changes') {
      colour = const Color(0xFFB45309);
      icon = Icons.cloud_upload_outlined;
    } else if (status == 'Showing cached data') {
      icon = Icons.storage_outlined;
    }

    return Row(
      children: [
        Icon(icon, size: 19, color: colour),

        const SizedBox(width: 8),

        Expanded(
          child: Text(
            status,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: colour,
            ),
          ),
        ),
      ],
    );
  }

  // Displays an error message without removing the current interface.
  Widget _errorBanner({required String message, VoidCallback? onDismiss}) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFEE2E2),

      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),

      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppColors.error),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: AppColors.error),
            ),
          ),

          if (onDismiss != null)
            IconButton(
              tooltip: 'Dismiss error',
              onPressed: onDismiss,
              icon: const Icon(Icons.close),
            ),
        ],
      ),
    );
  }

  // Requests confirmation before ending the authentication session.
  Future<void> _confirmSignOut(BuildContext context) async {
    final mistakes = context.read<MistakeProvider>();

    String message = 'Are you sure you want to log out?';

    // Warns the student when data synchronisation is still pending.
    if (mistakes.hasPendingWrites ||
        mistakes.pendingOperations > 0 ||
        mistakes.checkingPendingWrites) {
      message =
          'Some changes may not have been synchronised yet. '
          'It is recommended to wait until synchronisation finishes. '
          'Do you still want to log out?';
    }

    bool? confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Logout'),
          content: Text(message),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },

              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    // Ensures the interface still exists after the dialog is closed.
    if (confirmed == true && context.mounted) {
      await context.read<AuthProvider>().signOut();
    }
  }
}

// Provides temporary content for destinations still under development.
class _PlaceholderScreen extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _PlaceholderScreen({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 64, color: AppColors.primary),

            const SizedBox(height: 16),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
