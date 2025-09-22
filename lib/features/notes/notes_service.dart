import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotesService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? '';

  /// Add a new note
  Future<void> addNote(String title, String body) async {
    if (_uid.isEmpty) return;

    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('notes')
        .add({
      'title': title,
      'body': body,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  /// Get all notes (live)
  Stream<List<Map<String, dynamic>>> getNotes() {
    if (_uid.isEmpty) return const Stream.empty();

    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('notes')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
      return {
        'id': doc.id,
        'title': doc['title'],
        'body': doc['body'],
        'timestamp': doc['timestamp'],
      };
    }).toList());
  }

  /// Delete note by ID
  Future<void> deleteNote(String noteId) async {
    if (_uid.isEmpty) return;

    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('notes')
        .doc(noteId)
        .delete();
  }
}
