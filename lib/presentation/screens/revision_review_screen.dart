import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/mistake.dart';

import '../providers/mistake_provider.dart';

import 'mistake_details_screen.dart';

// Displays pending mistakes for a selected revision topic.
class RevisionReviewScreen extends StatelessWidget {
  final String subject;
  final String topic;

  const RevisionReviewScreen({
    super.key,
    required this.subject,
    required this.topic,
  });

  @override
  Widget build(BuildContext context) {
    final mistakes = context.watch<MistakeProvider>();

    // Retrieves records belonging to the selected subject and topic.
    List<Mistake> matchingMistakes = mistakes.filterMistakes(
      subject: subject,
      topic: topic,
    );

    List<Mistake> pendingMistakes = [];

    // Mastered mistakes no longer require revision.
    for (Mistake mistake in matchingMistakes) {
      if (!mistake.isMastered) {
        pendingMistakes.add(mistake);
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Review Mistakes')),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                topic,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                subject,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: 16),

              // Displays the current synchronisation state.
              Row(
                children: [
                  const Icon(
                    Icons.sync,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(
                      mistakes.syncStatus,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),

              if (mistakes.writeError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    mistakes.writeError!,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),

              if (mistakes.loadError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    mistakes.loadError!,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),

              const SizedBox(height: 24),

              if (mistakes.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (mistakes.loadError != null && mistakes.mistakes.isEmpty)
                const Text(
                  'Unable to retrieve mistakes.',
                  style: TextStyle(color: AppColors.error),
                )
              else ...[
                Text(
                  '${pendingMistakes.length} pending mistakes',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 16),

                if (pendingMistakes.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),

                    child: Column(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 52,
                          color: AppColors.secondary,
                        ),

                        SizedBox(height: 16),

                        Text(
                          'No pending mistakes remain for this topic.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  )
                else
                  for (Mistake mistake in pendingMistakes)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _mistakeCard(context, mistake),
                    ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Opens the existing details screen instead of duplicating its functionality.
  Widget _mistakeCard(BuildContext context, Mistake mistake) {
    bool isPracticing = mistake.status == Mistake.practicing;

    Color statusColour = isPracticing
        ? const Color(0xFFB45309)
        : AppColors.error;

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
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) {
                return MistakeDetailsScreen(mistakeId: mistake.id);
              },
            ),
          );
        },

        child: Padding(
          padding: const EdgeInsets.all(18),

          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mistake.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      mistake.category,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      isPracticing ? 'Practicing' : 'Unresolved',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: statusColour,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              const Icon(Icons.chevron_right, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
