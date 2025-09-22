import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChecklistService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String uid = FirebaseAuth.instance.currentUser!.uid;

  Future<void> saveChecklist(List<Map<String, dynamic>> checklist) async {
    await _firestore.collection('users').doc(uid).set({
      'checklist': checklist,
    }, SetOptions(merge: true));
  }

  Stream<List<Map<String, dynamic>>> getChecklist() {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists || snapshot.data()?['checklist'] == null) {
        return [];
      }
      final list = List<Map<String, dynamic>>.from(snapshot.data()!['checklist']);
      return list;
    });
  }
}
