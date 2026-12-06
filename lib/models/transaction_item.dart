enum TransactionType {
  salary('salary', 'Gaji Masuk'),
  otherIncome('other_income', 'Uang Masuk'),
  expense('expense', 'Pengeluaran'),
  saving('saving', 'Tabungan');

  final String value;
  final String label;

  const TransactionType(this.value, this.label);

  bool get isIncome =>
      this == TransactionType.salary || this == TransactionType.otherIncome;

  static TransactionType fromString(String value) {
    if (value == 'income') return TransactionType.salary;
    return TransactionType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => TransactionType.expense,
    );
  }
}

class TransactionItem {
  final int? id;
  final int cycleId;
  final String title;
  final double amount;
  final TransactionType type;
  final String category;
  final String note;
  final DateTime date;

  const TransactionItem({
    this.id,
    required this.cycleId,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    this.note = '',
    required this.date,
  });

  factory TransactionItem.fromMap(Map<String, dynamic> map) {
    return TransactionItem(
      id: map['id'] as int?,
      cycleId: map['cycle_id'] as int,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: TransactionType.fromString(map['type'] as String),
      category: map['category'] as String,
      note: (map['note'] as String?) ?? '',
      date: DateTime.parse(map['date'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'cycle_id': cycleId,
      'title': title,
      'amount': amount,
      'type': type.value,
      'category': category,
      'note': note,
      'date': date.toIso8601String(),
    };
  }

  TransactionItem copyWith({
    int? id,
    int? cycleId,
    String? title,
    double? amount,
    TransactionType? type,
    String? category,
    String? note,
    DateTime? date,
  }) {
    return TransactionItem(
      id: id ?? this.id,
      cycleId: cycleId ?? this.cycleId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      note: note ?? this.note,
      date: date ?? this.date,
    );
  }
}
