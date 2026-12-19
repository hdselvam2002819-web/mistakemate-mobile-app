import '../entities/mistake.dart';
import '../entities/mistake_snapshot.dart';
import '../repositories/mistake_repository.dart';

class MistakeUseCases {
  final MistakeRepository repository;

  MistakeUseCases(this.repository);

  String newMistakeId(String uid) {
    return repository.newMistakeId(uid);
  }

  Stream<MistakeSnapshot> watchMistakes(String uid) {
    return repository.watchMistakes(uid);
  }

  Future<void> addMistake(String uid, Mistake mistake) async {
    validateMistake(mistake);

    await repository.addMistake(uid, mistake);
  }

  Future<void> updateMistake(String uid, Mistake mistake) async {
    validateMistake(mistake);

    await repository.updateMistake(uid, mistake);
  }

  Future<void> deleteMistake(String uid, String mistakeId) {
    return repository.deleteMistake(uid, mistakeId);
  }

  Future<void> updateStatus(String uid, String mistakeId, String status) async {
    validateStatus(status);

    await repository.updateStatus(uid, mistakeId, status);
  }

  Future<void> waitForPendingWrites() {
    return repository.waitForPendingWrites();
  }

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

    if (mistake.difficulty < 1 || mistake.difficulty > 3) {
      throw FormatException('Please select a valid difficulty.');
    }

    if (mistake.confidence < 1 || mistake.confidence > 3) {
      throw FormatException('Please select a valid confidence level.');
    }

    validateStatus(mistake.status);
  }

  void validateStatus(String status) {
    if (status != Mistake.unresolved &&
        status != Mistake.practicing &&
        status != Mistake.mastered) {
      throw FormatException('Invalid recovery status.');
    }
  }

  List<Mistake> filterMistakes(
    List<Mistake> mistakes, {
    String search = '',
    String? status,
    String? category,
    String? subject,
    String? topic,
  }) {
    List<Mistake> results = [];

    String query = search.trim().toLowerCase();

    for (Mistake mistake in mistakes) {
      bool matchesSearch =
          mistake.subject.toLowerCase().contains(query) ||
          mistake.topic.toLowerCase().contains(query) ||
          mistake.description.toLowerCase().contains(query) ||
          mistake.correction.toLowerCase().contains(query);

      bool matchesStatus = status == null || mistake.status == status;

      bool matchesCategory = category == null || mistake.category == category;

      bool matchesSubject =
          subject == null ||
          mistake.subject.trim().toLowerCase() == subject.trim().toLowerCase();

      bool matchesTopic =
          topic == null ||
          mistake.topic.trim().toLowerCase() == topic.trim().toLowerCase();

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
