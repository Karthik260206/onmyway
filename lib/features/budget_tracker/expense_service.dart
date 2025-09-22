import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'expense_model.dart';

class ExpenseService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser?.uid ?? '';

  /// Add expense
  Future<void> addExpense(String category, double amount) async {
    if (_uid.isEmpty) return;

    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('expenses')
        .add({
      'category': category,
      'amount': amount,
      'timestamp': FieldValue.serverTimestamp(),
      'added_by_email': user.email ?? 'unknown@example.com',
    });
  }

  /// Get all expenses
  Stream<List<Expense>> getExpenses() {
    if (_uid.isEmpty) return const Stream.empty();
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('expenses')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => Expense(
      category: doc['category'],
      amount: (doc['amount'] as num).toDouble(),
      id: doc.id,
    ))
        .toList());
  }

  /// Delete expense
  Future<void> deleteExpense(String expenseId) async {
    if (_uid.isEmpty) return;
    await _firestore
        .collection('users')
        .doc(_uid)
        .collection('expenses')
        .doc(expenseId)
        .delete();
  }
}
