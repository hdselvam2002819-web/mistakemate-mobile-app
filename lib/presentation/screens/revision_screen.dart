import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/revision_recommendation.dart';

import '../providers/mistake_provider.dart';

import 'revision_review_screen.dart';

// Displays personalised revision recommendations based on saved mistakes.
class RevisionScreen extends StatelessWidget {
  const RevisionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mistakes = context.watch<MistakeProvider>();

    // Obtains ranked recommendations from the domain use case.
    List<RevisionRecommendation> recommendations = mistakes.recommendations;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Focus on your weakest topic first',
            style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
          ),

          const SizedBox(height: 20),

          // Explains the source of the personalised recommendations.
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFEDE9FE),
              borderRadius: BorderRadius.circular(12),
            ),

            child: const Row(
              children: [
                Icon(Icons.lightbulb_outline, color: AppColors.primary),

                SizedBox(width: 10),

                Expanded(
                  child: Text(
                    'Recommendations from saved mistakes',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          const Text(
            'Topics are ranked using pending mistakes, '
            'difficulty and confidence levels.',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),

          const SizedBox(height: 28),

          const Text(
            'Recommended Topics',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 16),

          // Handles loading, retrieval failures and empty recommendations.
          if (mistakes.isLoading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (mistakes.loadError != null && mistakes.mistakes.isEmpty)
            const Text(
              'Unable to load revision recommendations.',
              style: TextStyle(color: AppColors.error),
            )
          else if (recommendations.isEmpty)
            _emptyRecommendations(mistakes.mistakes.isEmpty)
          else
            // Displays recommendations in the order calculated by the algorithm.
            for (RevisionRecommendation recommendation in recommendations)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _recommendationCard(context, recommendation),
              ),
        ],
      ),
    );
  }

  // Creates a reusable card for a recommended revision topic.
  Widget _recommendationCard(
    BuildContext context,
    RevisionRecommendation recommendation,
  ) {
    Color priorityColour = _priorityColour(recommendation.priority);

    // Selects the correct singular or plural label.
    String mistakeLabel = recommendation.pendingCount == 1
        ? 'mistake'
        : 'mistakes';

    return Card(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E0EB)),
      ),

      child: InkWell(
        onTap: () {
          // Opens pending mistakes belonging to the selected topic.
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) {
                return RevisionReviewScreen(
                  subject: recommendation.subject,
                  topic: recommendation.topic,
                );
              },
            ),
          );
        },

        child: Padding(
          padding: const EdgeInsets.all(18),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                recommendation.topic,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                '${recommendation.subject} - '
                '${recommendation.pendingCount} pending $mistakeLabel',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 14),

              // Displays the priority without exposing the internal score.
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),

                decoration: BoxDecoration(
                  color: priorityColour.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),

                child: Text(
                  '${recommendation.priority} Priority',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: priorityColour,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              const Divider(),

              const SizedBox(height: 8),

              const Row(
                children: [
                  Expanded(
                    child: Text(
                      'Review mistakes',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),

                  Icon(Icons.chevron_right, color: AppColors.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Distinguishes revision priorities using consistent colours.
  Color _priorityColour(String priority) {
    if (priority == 'High') {
      return AppColors.error;
    } else if (priority == 'Medium') {
      return const Color(0xFFB45309);
    } else {
      return AppColors.secondary;
    }
  }

  // Displays different messages for new students and completed revision.
  Widget _emptyRecommendations(bool hasNoMistakes) {
    String message;

    if (hasNoMistakes) {
      message =
          'Add your first mistake to receive personalised '
          'revision recommendations.';
    } else {
      message =
          'Great work! You have mastered all your '
          'recorded mistakes.';
    }

    return Card(
      color: AppColors.surface,
      elevation: 0,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E0EB)),
      ),

      child: Padding(
        padding: const EdgeInsets.all(28),

        child: Column(
          children: [
            Icon(
              hasNoMistakes
                  ? Icons.lightbulb_outline
                  : Icons.check_circle_outline,
              size: 48,
              color: AppColors.secondary,
            ),

            const SizedBox(height: 16),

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
}
