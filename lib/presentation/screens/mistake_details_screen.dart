import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';

import '../providers/mistake_provider.dart';
import '../widgets/mistake_widgets.dart';

import 'mistake_form_screen.dart';

// Displays an individual mistake and its available learning actions.
class MistakeDetailsScreen extends StatelessWidget {
  final String mistakeId;

  const MistakeDetailsScreen({super.key, required this.mistakeId});

  // Requests confirmation before permanently deleting a mistake.
  Future<void> _confirmDelete(BuildContext context) async {
    bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete mistake?'),
          content: const Text(
            'Are you sure you want to delete this mistake? '
            'This action cannot be undone.',
          ),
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
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final provider = context.read<MistakeProvider>();

    if (provider.findMistake(mistakeId) == null) {
      return;
    }

    bool accepted = provider.deleteMistake(mistakeId);

    if (accepted) {
      final messenger = ScaffoldMessenger.of(context);

      Navigator.pop(context);

      messenger.showSnackBar(
        const SnackBar(content: Text('Deletion submitted. Check sync status.')),
      );
    }
  }

  // Submits a recovery status update without editing the other fields.
  void _updateStatus(BuildContext context, String status) {
    final provider = context.read<MistakeProvider>();

    provider.updateStatus(mistakeId, status);
  }

  // Returns a colour based on the difficulty level.
  Color _difficultyColour(int difficulty) {
    if (difficulty == 1) {
      return const Color(0xFF15803D);
    } else if (difficulty == 2) {
      return const Color(0xFFB45309);
    } else if (difficulty == 3) {
      return AppColors.error;
    }

    return AppColors.textPrimary;
  }

  // Returns a colour based on the confidence level.
  Color _confidenceColour(int confidence) {
    if (confidence == 1) {
      return AppColors.error;
    } else if (confidence == 2) {
      return const Color(0xFFB45309);
    } else if (confidence == 3) {
      return const Color(0xFF15803D);
    }

    return AppColors.textPrimary;
  }

  // Displays the mistake description or correction in a read-only box.
  Widget _informationBox(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 10),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),

          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFD1D5DB)),
          ),

          child: Text(value, style: const TextStyle(fontSize: 15, height: 1.5)),
        ),
      ],
    );
  }

  // Displays a label and an optionally colour-coded value.
  Widget _detailRow(String label, String value, {Color? valueColour}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),

      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),

            TextSpan(
              text: value,
              style: TextStyle(
                color: valueColour ?? AppColors.textPrimary,
                fontWeight: valueColour == null
                    ? FontWeight.normal
                    : FontWeight.w600,
              ),
            ),
          ],
        ),
        style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MistakeProvider>();

    // Uses the latest record from Provider instead of an old copy.
    final mistake = provider.findMistake(mistakeId);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MistakeMate',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        backgroundColor: AppColors.navigationSurface,
        surfaceTintColor: Colors.transparent,

        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),

        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: Icon(Icons.school, color: AppColors.primary, size: 32),
          ),
        ],
      ),

      body: SafeArea(
        child: mistake == null
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'This mistake is no longer available.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Mistake Details',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 24),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                mistake.topic,
                                style: const TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text(
                                mistake.subject,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 10),

                        MistakeStatusChip(status: mistake.status),
                      ],
                    ),

                    const SizedBox(height: 24),

                    _detailRow('Category', mistake.category),

                    _detailRow(
                      'Difficulty',
                      MistakeUi.difficultyLabel(mistake.difficulty),
                      valueColour: _difficultyColour(mistake.difficulty),
                    ),

                    _detailRow(
                      'Confidence',
                      MistakeUi.confidenceLabel(mistake.confidence),
                      valueColour: _confidenceColour(mistake.confidence),
                    ),

                    const SizedBox(height: 24),

                    _informationBox('Mistake description', mistake.description),

                    const SizedBox(height: 24),

                    _informationBox(
                      'Correction / explanation',
                      mistake.correction,
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Update recovery status',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Status changes are submitted immediately.
                    // The selected option follows the latest snapshot.
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (String status in MistakeUi.statuses)
                          ChoiceChip(
                            label: Text(MistakeUi.statusLabel(status)),

                            selected: mistake.status == status,

                            selectedColor: MistakeUi.statusBackground(status),

                            labelStyle: TextStyle(
                              color: mistake.status == status
                                  ? MistakeUi.statusColour(status)
                                  : AppColors.textPrimary,
                            ),

                            onSelected: (selected) {
                              if (selected && mistake.status != status) {
                                _updateStatus(context, status);
                              }
                            },
                          ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      'Changes can be stored locally when offline.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const MistakeSyncNote(),

                    const SizedBox(height: 24),

                    FilledButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) {
                              return MistakeFormScreen(mistake: mistake);
                            },
                          ),
                        );
                      },
                      child: const Text('Edit Mistake'),
                    ),

                    const SizedBox(height: 12),

                    OutlinedButton(
                      onPressed: () {
                        _confirmDelete(context);
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        minimumSize: const Size(0, 52),
                        side: const BorderSide(color: AppColors.error),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Delete Mistake'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
