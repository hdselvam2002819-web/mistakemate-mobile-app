import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/mistake.dart';

// Converts mistake data between Firestore documents and domain entities.
// This keeps Firebase-specific data types outside the Domain Layer.
class MistakeModel {
  // Converts a Firestore document into a Mistake entity.
  static Mistake fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    Map<String, dynamic> data = document.data();

    return Mistake(
      // Uses the Firestore document ID as the mistake identifier.
      id: document.id,
      subject: data['subject'] as String,
      topic: data['topic'] as String,
      category: data['category'] as String,
      description: data['description'] as String,
      correction: data['correction'] as String,
      difficulty: data['difficulty'] as int,
      confidence: data['confidence'] as int,
      status: data['status'] as String,

      // Converts Firestore timestamps into Dart DateTime values.
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  // Converts a Mistake entity into a map for Firestore storage.
  static Map<String, dynamic> toMap(Mistake mistake) {
    return {
      // The ID is not stored again because Firestore uses it
      // as the document identifier.
      'subject': mistake.subject,
      'topic': mistake.topic,
      'category': mistake.category,
      'description': mistake.description,
      'correction': mistake.correction,
      'difficulty': mistake.difficulty,
      'confidence': mistake.confidence,
      'status': mistake.status,

      // Converts Dart DateTime values into Firestore timestamps.
      'createdAt': Timestamp.fromDate(mistake.createdAt),
      'updatedAt': Timestamp.fromDate(mistake.updatedAt),
    };
  }
}
