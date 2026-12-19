class Mistake {
  static const String unresolved = 'unresolved';
  static const String practicing = 'practicing';
  static const String mastered = 'mastered';

  final String id;
  final String subject;
  final String topic;
  final String category;
  final String description;
  final String correction;
  final int difficulty;
  final int confidence;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Mistake({
    required this.id,
    required this.subject,
    required this.topic,
    required this.category,
    required this.description,
    required this.correction,
    required this.difficulty,
    required this.confidence,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isMastered {
    return status == mastered;
  }
}
