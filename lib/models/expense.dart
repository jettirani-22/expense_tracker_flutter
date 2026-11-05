class Expense {
  final String id;
  final String title;
  final String category;
  final String note;
  final double amount;
  final DateTime date;
  final String type; // 'income' or 'expense'
  final String paymentMethod;

  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.note,
    this.type = 'expense',
    this.paymentMethod = 'Cash',
  });

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'category': category,
        'date': date.toIso8601String(),
        'note': note,
        'type': type,
        'payment_method': paymentMethod,
      };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: json['id'] as String,
        title: (json['title'] ?? json['description'] ?? '') as String,
        amount: (json['amount'] as num).toDouble(),
        category: (json['category'] ?? json['category_name'] ?? 'Other') as String,
        date: DateTime.parse((json['date'] ?? json['transaction_date']) as String),
        note: (json['note'] as String?) ?? '',
        type: (json['type'] as String?) ?? 'expense',
        paymentMethod: (json['payment_method'] as String?) ?? 'Cash',
      );
}
