import '../entities/mistake.dart';
import '../entities/revision_recommendation.dart';

class RevisionUseCase {
  int calculateMistakeScore(Mistake mistake) {
    if (mistake.isMastered) {
      return 0;
    }

    return 1 + mistake.difficulty + (4 - mistake.confidence);
  }

  String getPriority(int score) {
    if (score >= 15) {
      return 'High';
    } else if (score >= 8) {
      return 'Medium';
    } else {
      return 'Low';
    }
  }

  List<RevisionRecommendation> generateRecommendations(List<Mistake> mistakes) {
    Map<String, List<Mistake>> topicGroups = {};

    for (Mistake mistake in mistakes) {
      if (!mistake.isMastered) {
        String subject = mistake.subject.trim().toLowerCase();
        String topic = mistake.topic.trim().toLowerCase();

        String key = '$subject\n$topic';

        if (!topicGroups.containsKey(key)) {
          topicGroups[key] = [];
        }

        topicGroups[key]!.add(mistake);
      }
    }

    List<RevisionRecommendation> recommendations = [];

    for (List<Mistake> group in topicGroups.values) {
      int totalScore = 0;

      for (Mistake mistake in group) {
        totalScore += calculateMistakeScore(mistake);
      }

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

    recommendations.sort((a, b) {
      int comparison = b.score.compareTo(a.score);

      if (comparison == 0) {
        comparison = a.subject.toLowerCase().compareTo(b.subject.toLowerCase());
      }

      if (comparison == 0) {
        comparison = a.topic.toLowerCase().compareTo(b.topic.toLowerCase());
      }

      return comparison;
    });

    return recommendations;
  }
}
