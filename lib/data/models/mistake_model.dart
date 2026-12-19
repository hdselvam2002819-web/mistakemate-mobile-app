import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/mistake.dart';

class MistakeModel {
  static Mistake fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    Map<String, dynamic> data = document.data();

    return Mistake(
      id: document.id,
      subject: data['subject'] as String,
      topic: data['topic'] as String,
      category: data['category'] as String,
      description: data['description'] as String,
      correction: data['correction'] as String,
      difficulty: data['difficulty'] as int,
      confidence: data['confidence'] as int,
      status: data['status'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  static Map<String, dynamic> toMap(Mistake mistake) {
    return {
      'subject': mistake.subject,
      'topic': mistake.topic,
      'category': mistake.category,
      'description': mistake.description,
      'correction': mistake.correction,
      'difficulty': mistake.difficulty,
      'confidence': mistake.confidence,
      'status': mistake.status,
      'createdAt': Timestamp.fromDate(mistake.createdAt),
      'updatedAt': Timestamp.fromDate(mistake.updatedAt),
    };
  }
}
