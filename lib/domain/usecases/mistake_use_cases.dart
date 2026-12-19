import '../entities/mistake.dart';
import '../entities/mistake_snapshot.dart';
import '../repositories/mistake_repository.dart';

// Handles mistake management business rules, validation and filtering.
// Keeps the business logic separate from the UI and database operations.
class MistakeUseCases {
  final MistakeRepository repository;

  MistakeUseCases(this.repository);

  // Requests an identifier before creating a new mistake.
  String newMistakeId(String uid) {
    return repository.newMistakeId(uid);
  }

  // Observes changes to the user's mistake records and sync information.
  Stream<MistakeSnapshot> watchMistakes(String uid) {
    return repository.watchMistakes(uid);
  }

  // Validates the mistake before adding it to the user's records.
  Future<void> addMistake(String uid, Mistake mistake) async {
    validateMistake(mistake);

    await repository.addMistake(uid, mistake);
  }

  // Validates the updated details before modifying an existing mistake.
  Future<void> updateMistake(String uid, Mistake mistake) async {
    validateMistake(mistake);

    await repository.updateMistake(uid, mistake);
  }

  // Requests the deletion of the selected mistake.
  Future<void> deleteMistake(String uid, String mistakeId) {
    return repository.deleteMistake(uid, mistakeId);
  }

  // Ensures that only a valid recovery status can be assigned.
  Future<void> updateStatus(String uid, String mistakeId, String status) async {
    validateStatus(status);

    await repository.updateStatus(uid, mistakeId, status);
  }

  // Waits for acknowledgement of currently pending database changes.
  Future<void> waitForPendingWrites() {
    return repository.waitForPendingWrites();
  }

  // Checks whether all required mistake details are valid.
  // Prevents incomplete or invalid records from being submitted.
  void validateMistake(Mistake mistake) {
    if (mistake.subject.trim().isEmpty) {
      throw FormatException('Please enter a subject.');
    }

    if (mistake.topic.trim().isEmpty) {
      throw FormatException('Please enter a topic.');
    }

    if (mistake.category.trim().isEmpty) {
      throw FormatException('Please select a category.');
    }

    if (mistake.description.trim().isEmpty) {
      throw FormatException('Please describe your mistake.');
    }

    if (mistake.correction.trim().isEmpty) {
      throw FormatException('Please enter the correction.');
    }

    // Difficulty must be between 1 (Easy) and 3 (Hard).
    if (mistake.difficulty < 1 || mistake.difficulty > 3) {
      throw FormatException('Please select a valid difficulty.');
    }

    // Confidence must be between 1 (Low) and 3 (High).
    if (mistake.confidence < 1 || mistake.confidence > 3) {
      throw FormatException('Please select a valid confidence level.');
    }

    validateStatus(mistake.status);
  }

  // Restricts recovery status to the three supported values.
  void validateStatus(String status) {
    if (status != Mistake.unresolved &&
        status != Mistake.practicing &&
        status != Mistake.mastered) {
      throw FormatException('Invalid recovery status.');
    }
  }

  // Searches and filters the available mistake records.
  // Works with locally available records without requiring a network request.
  List<Mistake> filterMistakes(
    List<Mistake> mistakes, {
    String search = '',
    String? status,
    String? category,
    String? subject,
    String? topic,
  }) {
    List<Mistake> results = [];

    // Normalises the search text for case-insensitive searching.
    String query = search.trim().toLowerCase();

    for (Mistake mistake in mistakes) {
      // Searches across the subject, topic, description and correction.
      bool matchesSearch =
          mistake.subject.toLowerCase().contains(query) ||
          mistake.topic.toLowerCase().contains(query) ||
          mistake.description.toLowerCase().contains(query) ||
          mistake.correction.toLowerCase().contains(query);

      // A null filter means that no restriction is applied.
      bool matchesStatus = status == null || mistake.status == status;

      bool matchesCategory = category == null || mistake.category == category;

      // Ignores capitalisation and surrounding spaces when matching subjects.
      bool matchesSubject =
          subject == null ||
          mistake.subject.trim().toLowerCase() == subject.trim().toLowerCase();

      // Applies the same matching approach to topics.
      bool matchesTopic =
          topic == null ||
          mistake.topic.trim().toLowerCase() == topic.trim().toLowerCase();

      // Includes a mistake only when all active filter conditions are met.
      if (matchesSearch &&
          matchesStatus &&
          matchesCategory &&
          matchesSubject &&
          matchesTopic) {
        results.add(mistake);
      }
    }

    return results;
  }
}
