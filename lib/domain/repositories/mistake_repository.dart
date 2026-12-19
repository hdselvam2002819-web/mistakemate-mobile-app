import '../entities/mistake.dart';
import '../entities/mistake_snapshot.dart';

// Defines the mistake management operations required by the Domain Layer.
// The Data Layer provides the actual database implementation.
abstract class MistakeRepository {
  // Generates an identifier for a new mistake record.
  String newMistakeId(String uid);

  // Observes mistake records and their synchronisation information.
  Stream<MistakeSnapshot> watchMistakes(String uid);

  // CREATE: Adds a new mistake to the user's records.
  Future<void> addMistake(String uid, Mistake mistake);

  // UPDATE: Modifies an existing mistake record.
  Future<void> updateMistake(String uid, Mistake mistake);

  // DELETE: Removes the selected mistake record.
  Future<void> deleteMistake(String uid, String mistakeId);

  // Updates the recovery status of a mistake.
  Future<void> updateStatus(String uid, String mistakeId, String status);

  // Waits for server acknowledgement of currently pending writes.
  Future<void> waitForPendingWrites();
}
