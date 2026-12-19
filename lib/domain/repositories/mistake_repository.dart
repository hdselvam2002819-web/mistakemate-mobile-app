import '../entities/mistake.dart';
import '../entities/mistake_snapshot.dart';

abstract class MistakeRepository {
  String newMistakeId(String uid);

  Stream<MistakeSnapshot> watchMistakes(String uid);

  Future<void> addMistake(String uid, Mistake mistake);

  Future<void> updateMistake(String uid, Mistake mistake);

  Future<void> deleteMistake(String uid, String mistakeId);

  Future<void> updateStatus(String uid, String mistakeId, String status);

  Future<void> waitForPendingWrites();
}
