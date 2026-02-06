import 'dart:convert';

class Transaction {
  final double amount;
  final DateTime date;
  final String remarks;

  Transaction({
    required this.amount,
    required this.date,
    required this.remarks,
  });

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'date': date.toIso8601String(),
      'remarks': remarks,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      amount: map['amount'],
      date: DateTime.parse(map['date']),
      remarks: map['remarks'] ?? '',
    );
  }

  static List<Transaction> fromJsonList(String jsonString) {
    final List decoded = jsonDecode(jsonString);
    return decoded.map((e) => Transaction.fromMap(e)).toList();
  }

  static String toJsonList(List<Transaction> transactions) {
    return jsonEncode(transactions.map((e) => e.toMap()).toList());
  }
}
