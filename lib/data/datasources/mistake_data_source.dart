import 'package:cloud_firestore/cloud_firestore.dart';

// Handles mistake records and direct communication with Cloud Firestore.
class MistakeDataSource {
  final FirebaseFirestore firestore;

  MistakeDataSource(this.firestore);

  // Returns the mistake collection belonging to a specific user.
  // Collection path: users/{uid}/mistakes
  CollectionReference<Map<String, dynamic>> getCollection(String uid) {
    return firestore.collection('users').doc(uid).collection('mistakes');
  }

  // Generates a unique document ID before creating a mistake record.
  String newMistakeId(String uid) {
    return getCollection(uid).doc().id;
  }

  // Listens for real-time changes to the user's mistake records.
  Stream<QuerySnapshot<Map<String, dynamic>>> watchMistakes(String uid) {
    return getCollection(uid)
        // Displays the most recently created mistakes first.
        .orderBy('createdAt', descending: true)
        // Includes cache and pending write information for sync feedback.
        .snapshots(includeMetadataChanges: true);
  }

  // CREATE: Saves a new mistake using its generated document ID.
  Future<void> addMistake(
    String uid,
    String mistakeId,
    Map<String, dynamic> data,
  ) async {
    await getCollection(uid).doc(mistakeId).set(data);
  }

  // UPDATE: Modifies an existing mistake record.
  Future<void> updateMistake(
    String uid,
    String mistakeId,
    Map<String, dynamic> data,
  ) async {
    await getCollection(uid).doc(mistakeId).update(data);
  }

  // DELETE: Removes the selected mistake record.
  Future<void> deleteMistake(String uid, String mistakeId) async {
    await getCollection(uid).doc(mistakeId).delete();
  }

  // Updates the recovery status without changing unrelated fields.
  Future<void> updateStatus(String uid, String mistakeId, String status) async {
    await getCollection(uid).doc(mistakeId).update({
      'status': status,

      // Records when the recovery status was last modified.
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  // Waits for currently pending Firestore writes to be acknowledged
  // by the server. This may remain pending while the device is offline.
  Future<void> waitForPendingWrites() async {
    await firestore.waitForPendingWrites();
  }
}
