import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/learning_progress.dart';

import '../providers/mistake_provider.dart';

// Displays learning statistics calculated from the student's mistake records.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mistakes = context.watch<MistakeProvider>();

    // Retrieves statistics calculated by the progress domain use case.
    LearningProgress progress = mistakes.progress;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (mistakes.isLoading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (mistakes.loadError != null && mistakes.mistakes.isEmpty)
            const Text(
              'Unable to load learning progress.',
              style: TextStyle(color: AppColors.error),
            )
          else ...[
            _overallRecoveryCard(progress),

            const SizedBox(height: 28),

            const Text(
              'Recovery by subject',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 16),

            _subjectRecoveryCard(progress),

            const SizedBox(height: 28),

            const Text(
              'Mistake category analysis',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 16),

            _categoryAnalysisCard(progress),

            const SizedBox(height: 24),

            _encouragementCard(progress),
          ],
        ],
      ),
    );
  }

  // Maintains a consistent appearance across progress cards.
  RoundedRectangleBorder _cardShape() {
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xFFE2E0EB)),
    );
  }

  // Displays overall recovery using a circular progress indicator.
  Widget _overallRecoveryCard(LearningProgress progress) {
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
            const Text(
              'Overall recovery rate',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 24),

            // Wrap allows the content to fit smaller mobile displays.
            Wrap(
              spacing: 20,
              runSpacing: 20,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 112,
                  height: 112,

                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 112,
                        height: 112,

                        child: CircularProgressIndicator(
                          // Converts the percentage into a value from 0 to 1.
                          value: progress.recoveryRate / 100,
                          strokeWidth: 10,
                          backgroundColor: const Color(0xFFE5E7EB),
                          color: AppColors.primary,
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(15),

                        child: FittedBox(
                          fit: BoxFit.scaleDown,

                          child: Text(
                            '${progress.recoveryRate.toStringAsFixed(0)}%',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${progress.masteredMistakes} of '
                      '${progress.totalMistakes}',
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Mistakes mastered',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '${progress.pendingMistakes} still pending',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Displays the recovery percentage for each recorded subject.
  Widget _subjectRecoveryCard(LearningProgress progress) {
    List<String> subjects = progress.recoveryBySubject.keys.toList();

    // Uses alphabetical order to keep subject presentation consistent.
    subjects.sort();

    return Card(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: _cardShape(),

      child: Padding(
        padding: const EdgeInsets.all(18),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (subjects.isEmpty)
              const Text(
                'Add mistakes to view recovery by subject.',
                style: TextStyle(color: AppColors.textSecondary),
              )
            else
              for (String subject in subjects)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),

                  child: _subjectProgressBar(
                    subject,
                    progress.recoveryBySubject[subject]!,
                  ),
                ),
          ],
        ),
      ),
    );
  }

  // Creates a reusable progress bar for an individual subject.
  Widget _subjectProgressBar(String subject, double recoveryRate) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                subject,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),

            const SizedBox(width: 10),

            Text(
              '${recoveryRate.toStringAsFixed(0)}%',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        LinearProgressIndicator(
          value: recoveryRate / 100,
          minHeight: 10,
          borderRadius: BorderRadius.circular(8),
          backgroundColor: const Color(0xFFE5E7EB),
          color: AppColors.primary,
        ),
      ],
    );
  }

  // Compares the frequency of different mistake categories.
  Widget _categoryAnalysisCard(LearningProgress progress) {
    List<MapEntry<String, int>> categories = progress.categoryCounts.entries
        .toList();

    // Displays the most frequently recorded categories first.
    categories.sort((first, second) {
      int comparison = second.value.compareTo(first.value);

      if (comparison == 0) {
        return first.key.compareTo(second.key);
      }

      return comparison;
    });

    int highestCount = 0;

    // Determines the scale used for the category comparison bars.
    for (MapEntry<String, int> category in categories) {
      if (category.value > highestCount) {
        highestCount = category.value;
      }
    }

    return Card(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: _cardShape(),

      child: Padding(
        padding: const EdgeInsets.all(18),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (categories.isEmpty)
              const Text(
                'Add mistakes to view category analysis.',
                style: TextStyle(color: AppColors.textSecondary),
              )
            else ...[
              const Text(
                'Number of recorded mistakes in each category',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),

              const SizedBox(height: 20),

              for (MapEntry<String, int> category in categories)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),

                  child: _categoryBar(
                    category.key,
                    category.value,
                    highestCount,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  // Creates a category comparison bar using the highest count as its scale.
  Widget _categoryBar(String category, int count, int highestCount) {
    double barValue = 0;

    // Prevents division by zero when no category records are available.
    if (highestCount > 0) {
      barValue = count / highestCount;
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                category,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(width: 10),

            Text(
              count.toString(),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.secondary,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        LinearProgressIndicator(
          value: barValue,
          minHeight: 12,
          borderRadius: BorderRadius.circular(6),
          backgroundColor: const Color(0xFFE5E7EB),
          color: AppColors.secondary,
        ),
      ],
    );
  }

  // Provides feedback appropriate to the student's current recovery progress.
  Widget _encouragementCard(LearningProgress progress) {
    String message;

    if (progress.totalMistakes == 0) {
      message = 'Start recording mistakes to track your learning progress.';
    } else if (progress.pendingMistakes == 0) {
      message = 'Excellent work! All your recorded mistakes are mastered.';
    } else {
      message = 'Keep practicing your weak topics.';
    }

    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: const Color(0xFFE0F2F1),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        children: [
          const Icon(Icons.emoji_events_outlined, color: AppColors.secondary),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
