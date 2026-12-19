import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/mistake.dart';

import '../providers/mistake_provider.dart';
import '../providers/mistake_ui_provider.dart';

import '../widgets/mistake_widgets.dart';

// Provides a common form for creating and editing mistake records.
class MistakeFormScreen extends StatelessWidget {
  final Mistake? mistake;

  const MistakeFormScreen({super.key, this.mistake});

  @override
  Widget build(BuildContext context) {
    // Creates separate form state for each Add or Edit operation.
    // Existing values are provided when editing a mistake.
    return ChangeNotifierProvider(
      create: (context) {
        return MistakeFormProvider(
          category: mistake?.category,
          difficulty: mistake?.difficulty ?? 2,
          confidence: mistake?.confidence ?? 2,
        );
      },
      child: _MistakeForm(mistake: mistake),
    );
  }
}

// Manages the form controllers and user input.
class _MistakeForm extends StatefulWidget {
  final Mistake? mistake;

  const _MistakeForm({this.mistake});

  @override
  State<_MistakeForm> createState() => _MistakeFormState();
}

class _MistakeFormState extends State<_MistakeForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _subjectController;
  late final TextEditingController _topicController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _correctionController;

  // Prevents the same form from being submitted more than once.
  bool _submitted = false;

  // Prevents multiple discard confirmation dialogs from opening.
  bool _discardDialogOpen = false;

  // Determines whether an existing mistake is being edited.
  bool get isEditing {
    return widget.mistake != null;
  }

  @override
  void initState() {
    super.initState();

    // Pre-fills the text fields when editing an existing mistake.
    // New mistake forms begin with empty text fields.
    _subjectController = TextEditingController(
      text: widget.mistake?.subject ?? '',
    );

    _topicController = TextEditingController(text: widget.mistake?.topic ?? '');

    _descriptionController = TextEditingController(
      text: widget.mistake?.description ?? '',
    );

    _correctionController = TextEditingController(
      text: widget.mistake?.correction ?? '',
    );
  }

  @override
  void dispose() {
    // Releases the controllers when the form is closed.
    _subjectController.dispose();
    _topicController.dispose();
    _descriptionController.dispose();
    _correctionController.dispose();

    super.dispose();
  }

  // Validates required text fields.
  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $fieldName.';
    }

    return null;
  }

  // Compares the current form values with their original values.
  // This prevents unnecessary confirmation dialogs when no changes exist.
  bool _hasUnsavedChanges() {
    final form = context.read<MistakeFormProvider>();
    final original = widget.mistake;

    return _subjectController.text != (original?.subject ?? '') ||
        _topicController.text != (original?.topic ?? '') ||
        _descriptionController.text != (original?.description ?? '') ||
        _correctionController.text != (original?.correction ?? '') ||
        form.category != original?.category ||
        form.difficulty != (original?.difficulty ?? 2) ||
        form.confidence != (original?.confidence ?? 2);
  }

  // Requests confirmation before discarding unsaved form changes.
  Future<void> _requestClose() async {
    if (_discardDialogOpen || _submitted) {
      return;
    }

    // Returns immediately if the student has not changed any values.
    if (!_hasUnsavedChanges()) {
      Navigator.pop(context);
      return;
    }

    // Closes the keyboard before displaying the confirmation dialog.
    FocusScope.of(context).unfocus();

    _discardDialogOpen = true;

    bool? discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Discard unsaved changes?'),

          content: const Text(
            'You have unsaved changes. If you leave this screen, '
            'your changes will be lost.',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Keep Editing'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              style: TextButton.styleFrom(foregroundColor: AppColors.error),

              child: const Text('Discard'),
            ),
          ],
        );
      },
    );

    _discardDialogOpen = false;

    // Closes the form only after the student confirms the discard action.
    if (mounted && discard == true) {
      Navigator.pop(context);
    }
  }

  // Displays feedback about a form operation.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // Validates and submits the mistake through MistakeProvider.
  void _saveMistake() {
    if (_submitted) {
      return;
    }

    // Prevents incomplete or invalid information from being submitted.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final form = context.read<MistakeFormProvider>();
    final mistakes = context.read<MistakeProvider>();

    if (form.category == null) {
      _showMessage('Please select a mistake category.');
      return;
    }

    FocusScope.of(context).unfocus();

    Mistake? original = widget.mistake;

    // Obtains the latest record before editing to preserve its current status.
    if (isEditing) {
      original = mistakes.findMistake(widget.mistake!.id);

      // Prevents editing a record that is no longer available.
      if (original == null) {
        _showMessage('This mistake is no longer available.');
        return;
      }
    }

    DateTime now = DateTime.now();

    // Creates a domain entity using the validated form information.
    // Editing preserves the existing ID, creation date and recovery status.
    Mistake mistake = Mistake(
      id: original?.id ?? mistakes.newMistakeId(),

      subject: _subjectController.text.trim(),

      topic: _topicController.text.trim(),

      category: form.category!,

      description: _descriptionController.text.trim(),

      correction: _correctionController.text.trim(),

      difficulty: form.difficulty,

      confidence: form.confidence,

      status: original?.status ?? Mistake.unresolved,

      createdAt: original?.createdAt ?? now,

      updatedAt: now,
    );

    _submitted = true;

    bool accepted;

    // Selects the appropriate operation according to the form mode.
    if (isEditing) {
      accepted = mistakes.updateMistake(mistake);
    } else {
      accepted = mistakes.addMistake(mistake);
    }

    // Allows another attempt if the provider rejects the submission.
    if (!accepted) {
      _submitted = false;

      _showMessage(mistakes.writeError ?? 'Unable to submit the mistake.');

      return;
    }

    final messenger = ScaffoldMessenger.of(context);

    // Returns without displaying the discard confirmation.
    Navigator.pop(context);

    // Submission does not necessarily mean cloud synchronisation is complete.
    // Firestore can retain pending writes while the device is offline.
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          isEditing
              ? 'Changes submitted. Check sync status.'
              : 'Mistake submitted. Check sync status.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Observes form selections and mistake synchronisation changes.
    final form = context.watch<MistakeFormProvider>();
    final mistakes = context.watch<MistakeProvider>();

    // Uses the latest recovery status when displaying an existing mistake.
    Mistake? currentMistake = widget.mistake;

    if (isEditing) {
      currentMistake =
          mistakes.findMistake(widget.mistake!.id) ?? widget.mistake;
    }

    String currentStatus = currentMistake?.status ?? Mistake.unresolved;

    // Uses the shared category options throughout the application.
    List<String> categories = List<String>.from(MistakeUi.categories);

    // Retains an existing category even if the category options change.
    if (form.category != null && !categories.contains(form.category)) {
      categories.add(form.category!);
    }

    // Intercepts Android back navigation to protect unsaved information.
    return PopScope<Object?>(
      canPop: false,

      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _requestClose();
        }
      },

      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.surface,

          leading: BackButton(onPressed: _requestClose),

          title: Text(
            isEditing ? 'Edit Mistake' : 'Add Mistake',

            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),

          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 20),

              child: Icon(
                Icons.school_outlined,
                color: AppColors.primary,
                size: 30,
              ),
            ),
          ],
        ),

        body: SafeArea(
          // Allows the entire form to remain accessible on smaller screens.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),

            child: Form(
              key: _formKey,

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,

                children: [
                  // Displays instructions according to the selected form mode.
                  Text(
                    isEditing
                        ? 'Update your recorded learning mistake.'
                        : 'Record a mistake and learn how to improve.',

                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Subject input.
                  _textField(
                    label: 'Subject *',
                    hint: 'Enter subject',
                    controller: _subjectController,
                    fieldName: 'a subject',
                  ),

                  const SizedBox(height: 20),

                  // Topic input.
                  _textField(
                    label: 'Topic *',
                    hint: 'Enter topic',
                    controller: _topicController,
                    fieldName: 'a topic',
                  ),

                  const SizedBox(height: 20),

                  // Category selection.
                  _fieldLabel('Mistake category *'),

                  const SizedBox(height: 8),

                  DropdownButtonFormField<String>(
                    initialValue: form.category,

                    isExpanded: true,

                    decoration: const InputDecoration(
                      hintText: 'Select category',
                    ),

                    items: categories.map((category) {
                      return DropdownMenuItem<String>(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),

                    // Updates the selected category through Provider.
                    onChanged: form.changeCategory,

                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a mistake category.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // Records what went wrong.
                  _textField(
                    label: 'Mistake description *',
                    hint: 'What went wrong?',
                    controller: _descriptionController,
                    fieldName: 'a mistake description',
                    maxLines: 4,
                  ),

                  const SizedBox(height: 20),

                  // Records the correct answer or learning explanation.
                  _textField(
                    label: 'Correction / explanation *',
                    hint: 'What is the correct answer or method?',
                    controller: _correctionController,
                    fieldName: 'a correction or explanation',
                    maxLines: 4,
                  ),

                  const SizedBox(height: 24),

                  // Difficulty selection uses values from 1 to 3.
                  _levelSelector(
                    title: 'Difficulty',
                    labels: const ['Easy', 'Medium', 'Hard'],
                    selectedValue: form.difficulty,
                    onChanged: form.changeDifficulty,
                  ),

                  const SizedBox(height: 24),

                  // Confidence selection uses values from 1 to 3.
                  _levelSelector(
                    title: 'Confidence level',
                    labels: const ['Low', 'Medium', 'High'],
                    selectedValue: form.confidence,
                    onChanged: form.changeConfidence,
                  ),

                  const SizedBox(height: 24),

                  // New mistakes start as unresolved.
                  // Existing recovery statuses are preserved during editing.
                  Container(
                    padding: const EdgeInsets.all(14),

                    decoration: BoxDecoration(
                      color: const Color(0xFFEDE9FE),
                      borderRadius: BorderRadius.circular(12),
                    ),

                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppColors.primary,
                          size: 20,
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            isEditing
                                ? 'Current status: '
                                      '${MistakeUi.statusLabel(currentStatus)}'
                                : 'Initial status: Unresolved',

                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Uses the same submission method for both form modes.
                  FilledButton.icon(
                    onPressed: _saveMistake,

                    icon: Icon(isEditing ? Icons.check : Icons.save_outlined),

                    label: Text(isEditing ? 'Save Changes' : 'Save Mistake'),
                  ),

                  // Allows students to cancel an editing operation.
                  if (isEditing) ...[
                    const SizedBox(height: 8),

                    TextButton(
                      onPressed: _requestClose,
                      child: const Text('Cancel'),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Explains that internet access is not required to submit
                  // mistake changes for an existing authenticated session.
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,

                    children: [
                      Icon(
                        Icons.cloud_off_outlined,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),

                      SizedBox(width: 8),

                      Flexible(
                        child: Text(
                          'Available offline',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Displays the current synchronisation state.
                  Text(
                    mistakes.syncStatus,

                    textAlign: TextAlign.center,

                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  // Displays any error reported by a write operation.
                  if (mistakes.writeError != null) ...[
                    const SizedBox(height: 12),

                    Text(
                      mistakes.writeError!,

                      textAlign: TextAlign.center,

                      style: const TextStyle(color: AppColors.error),
                    ),
                  ],

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Provides consistent styling for form field labels.
  Widget _fieldLabel(String label) {
    return Text(
      label,

      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
    );
  }

  // Creates a reusable validated text input field.
  Widget _textField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required String fieldName,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        _fieldLabel(label),

        const SizedBox(height: 8),

        TextFormField(
          controller: controller,

          maxLines: maxLines,

          textCapitalization: TextCapitalization.sentences,

          keyboardType: maxLines > 1
              ? TextInputType.multiline
              : TextInputType.text,

          decoration: InputDecoration(
            hintText: hint,
            alignLabelWithHint: maxLines > 1,
          ),

          validator: (value) {
            return _validateRequired(value, fieldName);
          },
        ),
      ],
    );
  }

  // Creates reusable selection controls for difficulty and confidence.
  Widget _levelSelector({
    required String title,
    required List<String> labels,
    required int selectedValue,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        _fieldLabel(title),

        const SizedBox(height: 10),

        // Wrap allows the options to fit on different screen sizes.
        Wrap(
          spacing: 10,
          runSpacing: 8,

          children: List.generate(labels.length, (index) {
            int value = index + 1;

            bool selected = selectedValue == value;

            return ChoiceChip(
              label: Text(labels[index]),

              selected: selected,

              showCheckmark: false,

              selectedColor: const Color(0xFFE5DFFF),

              backgroundColor: AppColors.surface,

              labelStyle: TextStyle(
                fontWeight: FontWeight.w600,

                color: selected ? AppColors.primary : AppColors.textPrimary,
              ),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),

                side: BorderSide(
                  color: selected ? AppColors.primary : const Color(0xFFD1D5DB),
                ),
              ),

              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),

              // Updates the selected value without using setState().
              onSelected: (isSelected) {
                if (isSelected) {
                  onChanged(value);
                }
              },
            );
          }),
        ),
      ],
    );
  }
}
