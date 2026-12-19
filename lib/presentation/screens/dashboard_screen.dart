import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/learning_progress.dart';
import '../../domain/entities/revision_recommendation.dart';

import '../providers/auth_provider.dart';
import '../providers/mistake_provider.dart';
import '../providers/navigation_provider.dart';

import 'mistake_form_screen.dart';

// Displays the student's learning overview and recommended revision topic.
class DashboardScreen extends StatelessWidget {
  final Widget syncStatusBar;

  const DashboardScreen({super.key, required this.syncStatusBar});

  @override
  Widget build(BuildContext context) {
    // Observes authentication and mistake record changes.
    final auth = context.watch<AuthProvider>();
    final mistakes = context.watch<MistakeProvider>();

    // Obtains learning statistics calculated by the domain use cases.
    LearningProgress progress = mistakes.progress;
    List<RevisionRecommendation> recommendations = mistakes.recommendations;

    String name = auth.user?.displayName ?? '';

    // Provides a default name if profile information is unavailable.
    if (name.trim().isEmpty) {
      name = 'Student';
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Displays a personalised greeting for the signed-in student.
          Row(
            children: [
              Expanded(
                child: Text(
                  'Welcome back, $name!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Icon(
                Icons.waving_hand,
                size: 32,
                color: AppColors.welcomeIcon,
              ),
            ],
          ),
          const SizedBox(height: 10),

          const Text(
            'Every mistake is an opportunity to learn',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),

          // Displays synchronisation information below the greeting.
          syncStatusBar,
          const SizedBox(height: 28),

          // Waits for the initial mistake records to become available.
          if (mistakes.isLoading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          // Avoids displaying misleading zero statistics after a load error.
          else if (mistakes.loadError != null && mistakes.mistakes.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Unable to load your learning records.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.error),
              ),
            )
          else ...[
            // Displays the three learning statistics in a single row.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _statCard(
                      title: 'Total',
                      value: progress.totalMistakes.toString(),
                      colour: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statCard(
                      title: 'Pending',
                      value: progress.pendingMistakes.toString(),
                      colour: const Color(0xFFB45309),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _statCard(
                      title: 'Mastered',
                      value: progress.masteredMistakes.toString(),
                      colour: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Displays the overall learning recovery percentage.
            _recoveryCard(progress),
            const SizedBox(height: 28),

            const Text(
              'Recommended revision',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),

            // Displays the highest-ranked topic from the revision algorithm.
            if (recommendations.isNotEmpty)
              _recommendationCard(context, recommendations.first)
            else
              _emptyRecommendationCard(progress.totalMistakes),
          ],
          const SizedBox(height: 28),

          // Opens the mistake creation form directly from the dashboard.
          FilledButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return const MistakeFormScreen();
                  },
                ),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Mistake'),
          ),
        ],
      ),
    );
  }

  // Provides a consistent appearance for the dashboard cards.
  RoundedRectangleBorder _cardShape() {
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xFFE2E0EB)),
    );
  }

  // Creates a reusable card for an individual learning statistic.
  Widget _statCard({
    required String title,
    required String value,
    required Color colour,
  }) {
    return Card(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: _cardShape(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: colour,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Displays the percentage and visual progress of mastered mistakes.
  Widget _recoveryCard(LearningProgress progress) {
    return Card(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: _cardShape(),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Recovery Progress',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${progress.recoveryRate.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Converts the recovery percentage into a value from 0 to 1.
            LinearProgressIndicator(
              value: progress.recoveryRate / 100,
              minHeight: 10,
              borderRadius: BorderRadius.circular(8),
              backgroundColor: const Color(0xFFE5E7EB),
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  // Displays the highest-priority topic requiring further revision.
  Widget _recommendationCard(
    BuildContext context,
    RevisionRecommendation recommendation,
  ) {
    // Selects the correct singular or plural label for the pending count.
    String mistakeLabel = recommendation.pendingCount == 1
        ? 'mistake'
        : 'mistakes';

    return Card(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: _cardShape(),
      clipBehavior: Clip.antiAlias,

      // Makes the entire recommendation card selectable.
      child: InkWell(
        onTap: () {
          context.read<NavigationProvider>().selectPage(2);
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                recommendation.subject,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      recommendation.topic,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.primary),
                ],
              ),
              const SizedBox(height: 14),

              // Wrap prevents overflow when the recommendation text is long.
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  Text(
                    '${recommendation.pendingCount} pending $mistakeLabel',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    '${recommendation.priority} priority',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _priorityColour(recommendation.priority),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Displays an appropriate message when no recommendation is available.
  Widget _emptyRecommendationCard(int totalMistakes) {
    String message;

    if (totalMistakes == 0) {
      message =
          'Add your first mistake to receive '
          'personalised revision recommendations.';
    } else {
      message = 'Great work! You have mastered all your recorded mistakes.';
    }

    return Card(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: _cardShape(),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Icon(
              Icons.lightbulb_outline,
              size: 36,
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  // Assigns a display colour to each revision priority level.
  Color _priorityColour(String priority) {
    if (priority == 'High') {
      return AppColors.error;
    } else if (priority == 'Medium') {
      return const Color(0xFFB45309);
    } else {
      return AppColors.secondary;
    }
  }
}
