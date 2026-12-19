import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/mistake.dart';
import '../providers/mistake_provider.dart';

// Provides consistent labels and categories across mistake interfaces.
class MistakeUi {
  static const List<String> categories = [
    'Conceptual error',
    'Calculation error',
    'Careless mistake',
    'Misinterpretation',
    'Time management',
    'Other',
  ];

  static const List<String> statuses = [
    Mistake.unresolved,
    Mistake.practicing,
    Mistake.mastered,
  ];

  // Converts stored status values into user-friendly labels.
  static String statusLabel(String status) {
    if (status == Mistake.unresolved) {
      return 'Unresolved';
    } else if (status == Mistake.practicing) {
      return 'Practicing';
    } else if (status == Mistake.mastered) {
      return 'Mastered';
    }

    return status;
  }

  static String difficultyLabel(int difficulty) {
    if (difficulty == 1) {
      return 'Easy';
    } else if (difficulty == 2) {
      return 'Medium';
    } else if (difficulty == 3) {
      return 'Hard';
    }

    return 'Unknown';
  }

  static String confidenceLabel(int confidence) {
    if (confidence == 1) {
      return 'Low';
    } else if (confidence == 2) {
      return 'Medium';
    } else if (confidence == 3) {
      return 'High';
    }

    return 'Unknown';
  }

  // Uses different colours to distinguish recovery stages.
  static Color statusColour(String status) {
    if (status == Mistake.mastered) {
      return const Color(0xFF166534);
    } else if (status == Mistake.practicing) {
      return const Color(0xFF92400E);
    }

    return const Color(0xFF991B1B);
  }

  static Color statusBackground(String status) {
    if (status == Mistake.mastered) {
      return const Color(0xFFDCFCE7);
    } else if (status == Mistake.practicing) {
      return const Color(0xFFFEF3C7);
    }

    return const Color(0xFFFEE2E2);
  }
}

// Displays the current recovery status of a mistake.
class MistakeStatusChip extends StatelessWidget {
  final String status;

  const MistakeStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: MistakeUi.statusBackground(status),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        MistakeUi.statusLabel(status),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: MistakeUi.statusColour(status),
        ),
      ),
    );
  }
}

// Displays the actual synchronisation state and any related errors.
class MistakeSyncNote extends StatelessWidget {
  const MistakeSyncNote({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MistakeProvider>();

    Color colour = AppColors.textSecondary;
    IconData icon = Icons.sync;

    if (provider.syncStatus == 'All changes synced') {
      colour = AppColors.secondary;
      icon = Icons.cloud_done_outlined;
    } else if (provider.syncStatus == 'Sync error') {
      colour = AppColors.error;
      icon = Icons.error_outline;
    } else if (provider.syncStatus == 'Changes pending' ||
        provider.syncStatus == 'Checking pending changes') {
      colour = const Color(0xFFB45309);
      icon = Icons.cloud_upload_outlined;
    } else if (provider.syncStatus == 'Showing cached data') {
      icon = Icons.storage_outlined;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 19, color: colour),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                provider.syncStatus,
                style: TextStyle(color: colour, fontSize: 13),
              ),
            ),
          ],
        ),

        if (provider.loadError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              provider.loadError!,
              style: const TextStyle(color: AppColors.error),
            ),
          ),

        if (provider.writeError != null)
          Row(
            children: [
              Expanded(
                child: Text(
                  provider.writeError!,
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
              IconButton(
                tooltip: 'Dismiss error',
                onPressed: provider.clearWriteError,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
      ],
    );
  }
}
