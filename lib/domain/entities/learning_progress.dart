// Represents the student's overall learning progress.
// Contains recovery statistics and mistake category information.
class LearningProgress {
  final int totalMistakes;
  final int masteredMistakes;

  // Stores the recovery percentage for each subject.
  final Map<String, double> recoveryBySubject;

  // Stores the number of mistakes in each category.
  final Map<String, int> categoryCounts;

  const LearningProgress({
    required this.totalMistakes,
    required this.masteredMistakes,
    required this.recoveryBySubject,
    required this.categoryCounts,
  });

  // Calculates the number of mistakes that are not yet mastered.
  int get pendingMistakes {
    return totalMistakes - masteredMistakes;
  }

  // Calculates the overall recovery percentage.
  double get recoveryRate {
    // Prevents division by zero when no mistakes have been recorded.
    if (totalMistakes == 0) {
      return 0.0;
    }

    return (masteredMistakes / totalMistakes) * 100;
  }
}
