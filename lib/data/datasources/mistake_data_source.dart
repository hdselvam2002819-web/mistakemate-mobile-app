import 'package:cloud_firestore/cloud_firestore.dart';

class MistakeDataSource {
  final FirebaseFirestore firestore;

  MistakeDataSource(this.firestore);

  CollectionReference<Map<String, dynamic>> getCollection(String uid) {
    return firestore.collection('users').doc(uid).collection('mistakes');
  }

  String newMistakeId(String uid) {
    return getCollection(uid).doc().id;
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchMistakes(String uid) {
    return getCollection(uid)
        .orderBy('createdAt', descending: true)
        .snapshots(includeMetadataChanges: true);
  }

  Future<void> addMistake(
    String uid,
    String mistakeId,
    Map<String, dynamic> data,
  ) async {
    await getCollection(uid).doc(mistakeId).set(data);
  }

  Future<void> updateMistake(
    String uid,
    String mistakeId,
    Map<String, dynamic> data,
  ) async {
    await getCollection(uid).doc(mistakeId).update(data);
  }

  Future<void> deleteMistake(String uid, String mistakeId) async {
    await getCollection(uid).doc(mistakeId).delete();
  }

  Future<void> updateStatus(String uid, String mistakeId, String status) async {
    await getCollection(uid).doc(mistakeId).update({
      'status': status,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  Future<void> waitForPendingWrites() async {
    await firestore.waitForPendingWrites();
  }
}
