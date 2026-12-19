import '../entities/mistake.dart';
import '../entities/learning_progress.dart';

// Analyses mistake records to calculate the student's learning progress.
// Calculates recovery statistics and identifies common mistake categories.
class ProgressUseCase {
  // Generates learning progress statistics from available mistake records.
  // The calculation does not require an internet connection.
  LearningProgress calculateProgress(List<Mistake> mistakes) {
    int masteredCount = 0;

    // Stores the total number of mistakes for each subject.
    Map<String, int> subjectTotals = {};

    // Stores the number of mastered mistakes for each subject.
    Map<String, int> subjectMastered = {};

    // Preserves the original subject names for display purposes.
    Map<String, String> subjectNames = {};

    // Stores the frequency of each mistake category.
    Map<String, int> categoryCounts = {};

    // Stores the calculated recovery percentage for each subject.
    Map<String, double> recoveryBySubject = {};

    // Analyses each mistake to collect the required statistics.
    for (Mistake mistake in mistakes) {
      // Groups subjects consistently regardless of capitalisation.
      String subject = mistake.subject.trim().toLowerCase();
      String category = mistake.category;

      // Retains the first recorded subject name for display.
      if (!subjectNames.containsKey(subject)) {
        subjectNames[subject] = mistake.subject.trim();
      }

      // Increases the subject total, starting from zero if not recorded.
      subjectTotals[subject] = (subjectTotals[subject] ?? 0) + 1;

      // Counts how frequently each mistake category occurs.
      categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;

      // Counts mastered mistakes overall and within each subject.
      if (mistake.isMastered) {
        masteredCount++;

        subjectMastered[subject] = (subjectMastered[subject] ?? 0) + 1;
      }
    }

    // Calculates the recovery percentage for every recorded subject.
    for (String subject in subjectTotals.keys) {
      int total = subjectTotals[subject]!;

      // A subject with no mastered mistakes has a mastered count of zero.
      int mastered = subjectMastered[subject] ?? 0;

      // Recovery percentage = (Mastered mistakes / Total mistakes) x 100.
      double percentage = (mastered / total) * 100;

      // Uses the original subject name when presenting the result.
      recoveryBySubject[subjectNames[subject]!] = percentage;
    }

    // Returns the calculated statistics as a learning progress entity.
    return LearningProgress(
      totalMistakes: mistakes.length,
      masteredMistakes: masteredCount,
      recoveryBySubject: recoveryBySubject,
      categoryCounts: categoryCounts,
    );
  }
}
