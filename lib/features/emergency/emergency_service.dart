import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EmergencyService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current userId
  String? get userId => _auth.currentUser?.uid;

  // Add a contact
  Future<void> addContact(String name, String number) async {
    if (userId == null) return;

    await _firestore
        .collection("users")
        .doc(userId)
        .collection("trusted_contacts")
        .add({
      "name": name,
      "number": number,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  // Delete a contact
  Future<void> deleteContact(String contactId) async {
    if (userId == null) return;

    await _firestore
        .collection("users")
        .doc(userId)
        .collection("trusted_contacts")
        .doc(contactId)
        .delete();
  }

  // Stream contacts (auto updates UI when contacts change)
  Stream<QuerySnapshot> getContacts() {
    if (userId == null) {
      return const Stream.empty();
    }
    return _firestore
        .collection("users")
        .doc(userId)
        .collection("trusted_contacts")
        .orderBy("createdAt", descending: true)
        .snapshots();
  }
}
