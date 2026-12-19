import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/entities/mistake.dart';

import '../providers/mistake_provider.dart';
import '../providers/mistake_ui_provider.dart';

import '../widgets/mistake_widgets.dart';

import 'mistake_details_screen.dart';
import 'mistake_form_screen.dart';

// Provides temporary search and filter state for the library.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        return LibraryFilterProvider();
      },
      child: const _LibraryContent(),
    );
  }
}

class _LibraryContent extends StatefulWidget {
  const _LibraryContent();

  @override
  State<_LibraryContent> createState() => _LibraryContentState();
}

class _LibraryContentState extends State<_LibraryContent> {
  final TextEditingController _searchController = TextEditingController();

  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  // Removes focus from the search field and dismisses the keyboard.
  void _dismissSearchKeyboard() {
    _searchFocusNode.unfocus();
  }

  // Generates subject filter options from actual mistake records.
  // Normalisation avoids duplicate options such as Maths and maths.
  List<String> _getSubjects(List<Mistake> mistakes) {
    Map<String, String> subjects = {};

    for (Mistake mistake in mistakes) {
      String key = mistake.subject.trim().toLowerCase();

      if (!subjects.containsKey(key)) {
        subjects[key] = mistake.subject.trim();
      }
    }

    List<String> results = subjects.values.toList();

    results.sort((a, b) {
      return a.toLowerCase().compareTo(b.toLowerCase());
    });

    return results;
  }

  // Includes default categories and any categories already stored.
  List<String> _getCategories(List<Mistake> mistakes) {
    List<String> categories = List.of(MistakeUi.categories);

    for (Mistake mistake in mistakes) {
      if (!categories.contains(mistake.category)) {
        categories.add(mistake.category);
      }
    }

    return categories;
  }

  void _clearFilters() {
    _dismissSearchKeyboard();

    _searchController.clear();

    context.read<LibraryFilterProvider>().clearFilters();
  }

  // Opens the reusable form in Add mode.
  void _openAddMistake() {
    _dismissSearchKeyboard();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return const MistakeFormScreen();
        },
      ),
    );
  }

  // Displays a compact filter menu suitable for smaller screens.
  Widget _filterMenu({
    required String title,
    required String? selectedValue,
    required List<String> options,
    required ValueChanged<String?> onChanged,
    String Function(String)? labelBuilder,
  }) {
    String selectedLabel = title;

    if (selectedValue != null) {
      selectedLabel = labelBuilder == null
          ? selectedValue
          : labelBuilder(selectedValue);
    }

    return PopupMenuButton<String>(
      tooltip: 'Filter by $title',

      // Prevents the search keyboard from reopening after filtering.
      onOpened: _dismissSearchKeyboard,

      onSelected: (value) {
        _dismissSearchKeyboard();

        onChanged(value.isEmpty ? null : value);
      },

      onCanceled: _dismissSearchKeyboard,

      itemBuilder: (context) {
        return [
          PopupMenuItem<String>(value: '', child: Text('All $title')),

          for (String option in options)
            PopupMenuItem<String>(
              value: option,
              child: Text(labelBuilder == null ? option : labelBuilder(option)),
            ),
        ];
      },

      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),

        decoration: BoxDecoration(
          color: selectedValue == null
              ? AppColors.surface
              : const Color(0xFFE5DFFF),

          borderRadius: BorderRadius.circular(10),

          border: Border.all(
            color: selectedValue == null
                ? const Color(0xFFD1D5DB)
                : AppColors.primary,
          ),
        ),

        child: Row(
          children: [
            Expanded(
              child: Text(
                selectedLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const Icon(Icons.arrow_drop_down, size: 19),
          ],
        ),
      ),
    );
  }

  // Displays a summary of an individual mistake.
  Widget _mistakeCard(Mistake mistake) {
    return Card(
      color: AppColors.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),

      child: InkWell(
        borderRadius: BorderRadius.circular(16),

        onTap: () {
          _dismissSearchKeyboard();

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
          padding: const EdgeInsets.all(16),

          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${mistake.subject} - ${mistake.topic}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      mistake.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 12),

                    MistakeStatusChip(status: mistake.status),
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

  // Distinguishes an empty library from an unsuccessful search.
  Widget _emptyState(bool hasMistakes) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),

      child: Column(
        children: [
          Icon(
            hasMistakes ? Icons.search_off : Icons.menu_book_outlined,
            size: 58,
            color: AppColors.primary,
          ),

          const SizedBox(height: 16),

          Text(
            hasMistakes ? 'No matching mistakes' : 'No mistakes yet',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text(
            hasMistakes
                ? 'Try another search or change your filters.'
                : 'Record your first mistake and start learning from it.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),

          const SizedBox(height: 16),

          if (hasMistakes)
            TextButton(
              onPressed: _clearFilters,
              child: const Text('Clear filters'),
            )
          else
            FilledButton.icon(
              onPressed: _openAddMistake,
              icon: const Icon(Icons.add),
              label: const Text('Add Mistake'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MistakeProvider>();
    final filters = context.watch<LibraryFilterProvider>();

    List<String> subjects = _getSubjects(provider.mistakes);
    List<String> categories = _getCategories(provider.mistakes);

    // Reuses the existing domain-layer filtering functionality.
    List<Mistake> results = provider.filterMistakes(
      search: filters.search,
      subject: filters.subject,
      status: filters.status,
      category: filters.category,
    );

    bool hasFilters =
        filters.search.isNotEmpty ||
        filters.subject != null ||
        filters.status != null ||
        filters.category != null;

    return Scaffold(
      backgroundColor: Colors.transparent,

      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),

        children: [
          const Text(
            'My Library',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 20),

          TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            onChanged: filters.changeSearch,

            // Dismisses the keyboard when the user taps outside.
            onTapOutside: (_) {
              _dismissSearchKeyboard();
            },

            decoration: InputDecoration(
              hintText: 'Search subject or topic',
              prefixIcon: const Icon(Icons.search),

              suffixIcon: filters.search.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        filters.changeSearch('');
                      },
                      icon: const Icon(Icons.close),
                    )
                  : null,
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: _filterMenu(
                  title: 'Subject',
                  selectedValue: filters.subject,
                  options: subjects,
                  onChanged: filters.changeSubject,
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: _filterMenu(
                  title: 'Status',
                  selectedValue: filters.status,
                  options: MistakeUi.statuses,
                  onChanged: filters.changeStatus,
                  labelBuilder: MistakeUi.statusLabel,
                ),
              ),

              const SizedBox(width: 8),

              Expanded(
                child: _filterMenu(
                  title: 'Category',
                  selectedValue: filters.category,
                  options: categories,
                  onChanged: filters.changeCategory,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: Text(
                  '${results.length} '
                  '${results.length == 1 ? 'mistake' : 'mistakes'} found',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),

              if (hasFilters)
                TextButton(
                  onPressed: _clearFilters,
                  child: const Text('Clear filters'),
                ),
            ],
          ),

          const SizedBox(height: 12),

          if (provider.isLoading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (results.isEmpty && provider.loadError != null)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Unable to load mistake records.',
                textAlign: TextAlign.center,
              ),
            )
          else if (results.isEmpty)
            _emptyState(provider.mistakes.isNotEmpty)
          else
            for (Mistake mistake in results) _mistakeCard(mistake),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        tooltip: 'Add Mistake',
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: _openAddMistake,
        child: const Icon(Icons.add),
      ),
    );
  }
}
