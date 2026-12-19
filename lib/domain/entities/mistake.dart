// Represents an individual learning mistake recorded by a student.
// Contains the mistake details, correction and recovery information.
class Mistake {
  // Defines the available recovery statuses.
  static const String unresolved = 'unresolved';
  static const String practicing = 'practicing';
  static const String mastered = 'mastered';

  final String id;
  final String subject;
  final String topic;
  final String category;
  final String description;
  final String correction;

  // Difficulty level: 1 = Easy, 2 = Medium, 3 = Hard.
  final int difficulty;

  // Confidence level: 1 = Low, 2 = Medium, 3 = High.
  final int confidence;

  final String status;

  // Stores the original creation and latest modification dates.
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

  // Checks whether the student has mastered the mistake.
  bool get isMastered {
    return status == mastered;
  }
}
