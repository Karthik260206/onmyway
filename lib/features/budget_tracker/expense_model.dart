class Expense {
  String category;
  double amount;
  String id; // Firestore document id

  Expense({
    required this.category,
    required this.amount,
    required this.id,
  });
}
