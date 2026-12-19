import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/mistake.dart';
import '../../domain/entities/mistake_snapshot.dart';
import '../../domain/repositories/mistake_repository.dart';
import '../datasources/mistake_data_source.dart';
import '../models/mistake_model.dart';

// Implements the mistake repository defined in the Domain Layer.
// Handles data conversion, CRUD operations and Firestore errors.
class MistakeRepositoryImpl implements MistakeRepository {
  final MistakeDataSource dataSource;

  MistakeRepositoryImpl(this.dataSource);

  // Requests a unique ID for a new mistake record.
  @override
  String newMistakeId(String uid) {
    return dataSource.newMistakeId(uid);
  }

  // READ: Observes the user's mistake records and synchronisation metadata.
  @override
  Stream<MistakeSnapshot> watchMistakes(String uid) async* {
    try {
      await for (var snapshot in dataSource.watchMistakes(uid)) {
        List<Mistake> mistakes = [];

        // Converts each Firestore document into a domain entity.
        for (var document in snapshot.docs) {
          Mistake mistake = MistakeModel.fromDocument(document);
          mistakes.add(mistake);
        }

        // Passes the mistake records and sync metadata to the upper layers.
        // isFromCache identifies data retrieved from the local cache.
        // hasPendingWrites identifies local changes awaiting acknowledgement.
        yield MistakeSnapshot(
          mistakes: mistakes,
          isFromCache: snapshot.metadata.isFromCache,
          hasPendingWrites: snapshot.metadata.hasPendingWrites,
        );
      }
    } on FirebaseException catch (error) {
      // Converts Firestore errors into understandable messages.
      throw Exception(getErrorMessage(error.code));
    } on TypeError {
      // Handles unexpected field types in stored mistake records.
      throw Exception('A mistake record contains invalid data.');
    }
  }

  // CREATE: Converts and saves a new mistake record.
  @override
  Future<void> addMistake(String uid, Mistake mistake) async {
    try {
      Map<String, dynamic> data = MistakeModel.toMap(mistake);

      await dataSource.addMistake(uid, mistake.id, data);
    } on FirebaseException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

  // UPDATE: Converts and saves changes to an existing mistake.
  @override
  Future<void> updateMistake(String uid, Mistake mistake) async {
    try {
      Map<String, dynamic> data = MistakeModel.toMap(mistake);

      // Preserves the original creation date when editing a mistake.
      data.remove('createdAt');

      await dataSource.updateMistake(uid, mistake.id, data);
    } on FirebaseException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

  // DELETE: Removes a mistake belonging to the specified user.
  @override
  Future<void> deleteMistake(String uid, String mistakeId) async {
    try {
      await dataSource.deleteMistake(uid, mistakeId);
    } on FirebaseException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

  // Updates the recovery status of a selected mistake.
  @override
  Future<void> updateStatus(String uid, String mistakeId, String status) async {
    try {
      await dataSource.updateStatus(uid, mistakeId, status);
    } on FirebaseException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

  // Waits for server acknowledgement of currently pending local writes.
  // Used by the Provider to monitor synchronisation.
  @override
  Future<void> waitForPendingWrites() async {
    try {
      await dataSource.waitForPendingWrites();
    } on FirebaseException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

  // Converts Firestore error codes into user-friendly messages.
  String getErrorMessage(String code) {
    if (code == 'permission-denied') {
      return 'You do not have permission to access these records.';
    } else if (code == 'unavailable') {
      return 'The service is temporarily unavailable.';
    } else if (code == 'not-found') {
      return 'The selected mistake could not be found.';
    } else if (code == 'unauthenticated') {
      return 'Please sign in to continue.';
    } else if (code == 'deadline-exceeded') {
      return 'The request timed out. Please try again.';
    } else if (code == 'cancelled') {
      return 'The operation was cancelled.';
    } else {
      // Provides a general message for unexpected Firestore errors.
      return 'Unable to complete the operation. Please try again.';
    }
  }
}
