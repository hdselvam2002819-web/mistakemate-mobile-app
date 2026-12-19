import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/mistake.dart';
import '../../domain/entities/mistake_snapshot.dart';
import '../../domain/repositories/mistake_repository.dart';
import '../datasources/mistake_data_source.dart';
import '../models/mistake_model.dart';

class MistakeRepositoryImpl implements MistakeRepository {
  final MistakeDataSource dataSource;

  MistakeRepositoryImpl(this.dataSource);

  @override
  String newMistakeId(String uid) {
    return dataSource.newMistakeId(uid);
  }

  @override
  Stream<MistakeSnapshot> watchMistakes(String uid) async* {
    try {
      await for (var snapshot in dataSource.watchMistakes(uid)) {
        List<Mistake> mistakes = [];

        for (var document in snapshot.docs) {
          Mistake mistake = MistakeModel.fromDocument(document);
          mistakes.add(mistake);
        }

        yield MistakeSnapshot(
          mistakes: mistakes,
          isFromCache: snapshot.metadata.isFromCache,
          hasPendingWrites: snapshot.metadata.hasPendingWrites,
        );
      }
    } on FirebaseException catch (error) {
      throw Exception(getErrorMessage(error.code));
    } on TypeError {
      throw Exception('A mistake record contains invalid data.');
    }
  }

  @override
  Future<void> addMistake(String uid, Mistake mistake) async {
    try {
      Map<String, dynamic> data = MistakeModel.toMap(mistake);

      await dataSource.addMistake(uid, mistake.id, data);
    } on FirebaseException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

  @override
  Future<void> updateMistake(String uid, Mistake mistake) async {
    try {
      Map<String, dynamic> data = MistakeModel.toMap(mistake);

      data.remove('createdAt');

      await dataSource.updateMistake(uid, mistake.id, data);
    } on FirebaseException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

  @override
  Future<void> deleteMistake(String uid, String mistakeId) async {
    try {
      await dataSource.deleteMistake(uid, mistakeId);
    } on FirebaseException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

  @override
  Future<void> updateStatus(String uid, String mistakeId, String status) async {
    try {
      await dataSource.updateStatus(uid, mistakeId, status);
    } on FirebaseException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

  @override
  Future<void> waitForPendingWrites() async {
    try {
      await dataSource.waitForPendingWrites();
    } on FirebaseException catch (error) {
      throw Exception(getErrorMessage(error.code));
    }
  }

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
      return 'Unable to complete the operation. Please try again.';
    }
  }
}
