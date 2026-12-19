import '../entities/mistake.dart';
import '../entities/learning_progress.dart';

class ProgressUseCase {
  LearningProgress calculateProgress(List<Mistake> mistakes) {
    int masteredCount = 0;

    Map<String, int> subjectTotals = {};
    Map<String, int> subjectMastered = {};
    Map<String, String> subjectNames = {};
    Map<String, int> categoryCounts = {};
    Map<String, double> recoveryBySubject = {};

    for (Mistake mistake in mistakes) {
      String subject = mistake.subject.trim().toLowerCase();
      String category = mistake.category;

      if (!subjectNames.containsKey(subject)) {
        subjectNames[subject] = mistake.subject.trim();
      }

      subjectTotals[subject] = (subjectTotals[subject] ?? 0) + 1;

      categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;

      if (mistake.isMastered) {
        masteredCount++;

        subjectMastered[subject] = (subjectMastered[subject] ?? 0) + 1;
      }
    }

    for (String subject in subjectTotals.keys) {
      int total = subjectTotals[subject]!;
      int mastered = subjectMastered[subject] ?? 0;

      double percentage = (mastered / total) * 100;

      recoveryBySubject[subjectNames[subject]!] = percentage;
    }

    return LearningProgress(
      totalMistakes: mistakes.length,
      masteredMistakes: masteredCount,
      recoveryBySubject: recoveryBySubject,
      categoryCounts: categoryCounts,
    );
  }
}
