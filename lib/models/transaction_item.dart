class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.isIncome,
    required this.amount,
    required this.category,
    required this.date,
    this.note = '',
    this.receiptPath,
  });

  final String id;
  final bool isIncome;
  final int amount;
  final String category;
  final DateTime date;
  final String note;
  final String? receiptPath;

  Map<String, dynamic> toJson() => {
        'id': id,
        'isIncome': isIncome,
        'amount': amount,
        'category': category,
        'date': date.toIso8601String(),
        'note': note,
        'receiptPath': receiptPath,
      };

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id'] as String,
      isIncome: json['isIncome'] as bool,
      amount: (json['amount'] as num).toInt(),
      category: json['category'] as String,
      date: DateTime.parse(json['date'] as String),
      note: (json['note'] as String?) ?? '',
      receiptPath: json['receiptPath'] as String?,
    );
  }
}
