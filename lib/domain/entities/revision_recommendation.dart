class RevisionRecommendation {
  final String subject;
  final String topic;
  final int pendingCount;
  final int score;
  final String priority;

  const RevisionRecommendation({
    required this.subject,
    required this.topic,
    required this.pendingCount,
    required this.score,
    required this.priority,
  });
}
