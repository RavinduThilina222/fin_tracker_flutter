enum TransactionType { income, expense }

class TxnRecord {
  final int? id;
  final TransactionType type;
  final double amount;
  final String category;
  final String bucket; // Needs, Wants, Savings
  final DateTime date;
  final String note;

  const TxnRecord({
    this.id,
    required this.type,
    required this.amount,
    required this.category,
    required this.bucket,
    required this.date,
    this.note = '',
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'type': type.name,
        'amount': amount,
        'category': category,
        'bucket': bucket,
        'date_ms': date.millisecondsSinceEpoch,
        'note': note,
      };

  factory TxnRecord.fromMap(Map<String, Object?> map) => TxnRecord(
        id: map['id'] as int?,
        type: (map['type'] as String) == 'income'
            ? TransactionType.income
            : TransactionType.expense,
        amount: (map['amount'] as num).toDouble(),
        category: map['category'] as String,
        bucket: map['bucket'] as String,
        date: DateTime.fromMillisecondsSinceEpoch(map['date_ms'] as int),
        note: (map['note'] as String?) ?? '',
      );
}

class BudgetSummary {
  final double income;
  final double expense;
  final Map<String, double> bucketSpend;

  const BudgetSummary({
    required this.income,
    required this.expense,
    required this.bucketSpend,
  });

  double get balance => income - expense;
}
