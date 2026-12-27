import '../../../data/local/local_ledger_store.dart';
import '../domain/transaction_model.dart';

class TransactionRepository {
  TransactionRepository({LocalLedgerStore? store})
      : _store = store ?? LocalLedgerStore.instance;

  final LocalLedgerStore _store;

  Future<int> insert(TxnRecord txn) {
    return _store.update((transactions, _) {
      final nextId = transactions.fold<int>(
            0,
            (current, transaction) =>
                transaction.id != null && transaction.id! > current
                    ? transaction.id!
                    : current,
          ) +
          1;
      transactions.add(_withId(txn, nextId));
      return nextId;
    });
  }

  Future<int> insertAll(List<TxnRecord> newTransactions) {
    if (newTransactions.isEmpty) return Future<int>.value(0);
    return _store.update((transactions, _) {
      var nextId = transactions.fold<int>(
        0,
        (current, transaction) =>
            transaction.id != null && transaction.id! > current
                ? transaction.id!
                : current,
      );
      for (final transaction in newTransactions) {
        transactions.add(_withId(transaction, ++nextId));
      }
      return newTransactions.length;
    });
  }

  Future<int> update(TxnRecord txn) {
    final id = txn.id;
    if (id == null) throw ArgumentError.value(txn, 'txn', 'Must have an id.');
    return _store.update((transactions, _) {
      final index = transactions.indexWhere((record) => record.id == id);
      if (index == -1) return 0;
      transactions[index] = txn;
      return 1;
    });
  }

  Future<int> delete(int id) {
    return _store.update((transactions, _) {
      final previousLength = transactions.length;
      transactions.removeWhere((transaction) => transaction.id == id);
      return previousLength - transactions.length;
    });
  }

  Future<List<TxnRecord>> getAll({
    String? query,
    TransactionType? filterType,
  }) async {
    final transactions = await _store.getTransactions();
    final search = query?.trim().toLowerCase();
    final filtered = transactions.where((transaction) {
      if (filterType != null && transaction.type != filterType) return false;
      if (search != null &&
          search.isNotEmpty &&
          !transaction.category.toLowerCase().contains(search) &&
          !transaction.note.toLowerCase().contains(search)) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) {
        final byDate = b.date.compareTo(a.date);
        if (byDate != 0) return byDate;
        return (b.id ?? 0).compareTo(a.id ?? 0);
      });
    return filtered;
  }

  Future<Map<String, double>> getBudgetLimits() => _store.getBudgets();

  Future<void> setBudgetLimit(String bucket, double limit) {
    return _store.update((_, budgets) {
      budgets[bucket] = limit;
    });
  }

  Future<BudgetSummary> getMonthSummary(DateTime month) async {
    final start = DateTime(month.year, month.month, 1).millisecondsSinceEpoch;
    final end = DateTime(month.year, month.month + 1, 1).millisecondsSinceEpoch;
    final transactions = await _store.getTransactions();

    double income = 0;
    double expense = 0;
    final bucketSpend = <String, double>{'Needs': 0, 'Wants': 0, 'Savings': 0};

    for (final transaction in transactions) {
      final date = transaction.date.millisecondsSinceEpoch;
      if (date < start || date >= end) continue;
      if (transaction.type == TransactionType.income) {
        income += transaction.amount;
      } else {
        expense += transaction.amount;
        bucketSpend[transaction.bucket] =
            (bucketSpend[transaction.bucket] ?? 0) + transaction.amount;
      }
    }

    return BudgetSummary(
        income: income, expense: expense, bucketSpend: bucketSpend);
  }

  TxnRecord _withId(TxnRecord transaction, int id) => TxnRecord(
        id: id,
        type: transaction.type,
        amount: transaction.amount,
        category: transaction.category,
        bucket: transaction.bucket,
        date: transaction.date,
        note: transaction.note,
      );
}
