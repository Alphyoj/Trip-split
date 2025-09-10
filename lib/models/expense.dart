class Expense {
  int? id;
  int tripId;
  String title;
  double amount;
  String category;
  int paidBy;
  DateTime date;
  List<int> splitBetween;

  Expense({
    this.id,
    required this.tripId,
    required this.title,
    required this.amount,
    required this.category,
    required this.paidBy,
    required this.date,
    required this.splitBetween,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'trip_id': tripId,
      'title': title,
      'amount': amount,
      'category': category,
      'paid_by': paidBy,
      'date': date.toIso8601String(),
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      tripId: map['trip_id'],
      title: map['title'],
      amount: map['amount'],
      category: map['category'],
      paidBy: map['paid_by'],
      date: DateTime.parse(map['date']),
      splitBetween: [], 
    );
  }
}