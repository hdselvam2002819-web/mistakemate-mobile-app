class LearningProgress {
  final int totalMistakes;
  final int masteredMistakes;
  final Map<String, double> recoveryBySubject;
  final Map<String, int> categoryCounts;

  const LearningProgress({
    required this.totalMistakes,
    required this.masteredMistakes,
    required this.recoveryBySubject,
    required this.categoryCounts,
  });

  int get pendingMistakes {
    return totalMistakes - masteredMistakes;
  }

  double get recoveryRate {
    if (totalMistakes == 0) {
      return 0.0;
    }

    return (masteredMistakes / totalMistakes) * 100;
  }
}
