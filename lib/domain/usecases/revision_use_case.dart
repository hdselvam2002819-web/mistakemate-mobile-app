import '../entities/mistake.dart';
import '../entities/revision_recommendation.dart';

// Implements the rule-based Smart Revision algorithm.
// Identifies topics that require revision based on pending mistakes,
// difficulty levels and student confidence.
class RevisionUseCase {
  // Calculates the revision score of an individual mistake.
  int calculateMistakeScore(Mistake mistake) {
    // Mastered mistakes do not contribute to revision priority.
    if (mistake.isMastered) {
      return 0;
    }

    // Revision score = Base score + Difficulty + Confidence adjustment.
    // Higher difficulty and lower confidence increase the score.
    // The base score ensures every pending mistake contributes to the total.
    return 1 + mistake.difficulty + (4 - mistake.confidence);
  }

  // Classifies the combined topic score using predefined priority thresholds.
  String getPriority(int score) {
    if (score >= 15) {
      return 'High';
    } else if (score >= 8) {
      return 'Medium';
    } else {
      return 'Low';
    }
  }

  // Generates ranked revision recommendations from available mistake records.
  // Can operate offline because it does not require a network request.
  List<RevisionRecommendation> generateRecommendations(List<Mistake> mistakes) {
    // Groups pending mistakes according to their subject and topic.
    Map<String, List<Mistake>> topicGroups = {};

    for (Mistake mistake in mistakes) {
      // Only mistakes that are not yet mastered require further revision.
      if (!mistake.isMastered) {
        // Normalises subject and topic names to avoid duplicate groups
        // caused by differences in capitalisation or surrounding spaces.
        String subject = mistake.subject.trim().toLowerCase();
        String topic = mistake.topic.trim().toLowerCase();

        // Combines the subject and topic so that topics with the same
        // name in different subjects are grouped separately.
        String key = '$subject\n$topic';

        // Creates a new group if the subject and topic are not recorded.
        if (!topicGroups.containsKey(key)) {
          topicGroups[key] = [];
        }

        // Adds the current mistake to its corresponding topic group.
        topicGroups[key]!.add(mistake);
      }
    }

    List<RevisionRecommendation> recommendations = [];

    // Calculates a combined revision score for each topic group.
    for (List<Mistake> group in topicGroups.values) {
      int totalScore = 0;

      // Adding individual scores also considers the frequency of mistakes.
      // Topics with more pending mistakes generally receive higher scores.
      for (Mistake mistake in group) {
        totalScore += calculateMistakeScore(mistake);
      }

      // Creates a recommendation using the calculated topic statistics.
      recommendations.add(
        RevisionRecommendation(
          subject: group.first.subject.trim(),
          topic: group.first.topic.trim(),
          pendingCount: group.length,
          score: totalScore,
          priority: getPriority(totalScore),
        ),
      );
    }

    // Sorts recommendations from the highest to the lowest revision score.
    recommendations.sort((a, b) {
      int comparison = b.score.compareTo(a.score);

      // Uses alphabetical subject order when two scores are equal.
      if (comparison == 0) {
        comparison = a.subject.toLowerCase().compareTo(b.subject.toLowerCase());
      }

      // Uses alphabetical topic order when scores and subjects are equal.
      // This ensures a consistent recommendation order.
      if (comparison == 0) {
        comparison = a.topic.toLowerCase().compareTo(b.topic.toLowerCase());
      }

      return comparison;
    });

    return recommendations;
  }
}
