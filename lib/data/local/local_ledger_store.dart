import 'dart:convert';

import '../../features/transactions/domain/transaction_model.dart';
import 'app_database.dart';
import 'ledger_persistence.dart';

class LocalLedgerStore {
  LocalLedgerStore({
    LedgerPersistence? persistence,
    AppDatabase? legacyDatabase,
  })  : _persistence = persistence ?? createLedgerPersistence(),
        _legacyDatabase = legacyDatabase ?? AppDatabase.instance;

  static final LocalLedgerStore instance = LocalLedgerStore();

  static const _defaultBudgets = <String, double>{
    'Needs': 50000,
    'Wants': 30000,
    'Savings': 20000,
  };

  final LedgerPersistence _persistence;
  final AppDatabase _legacyDatabase;
  _LedgerData? _data;
  Future<_LedgerData>? _loadFuture;
  Future<void> _writeQueue = Future<void>.value();

  Future<List<TxnRecord>> getTransactions() async {
    final data = await _loadData();
    return List.unmodifiable(data.transactions);
  }

  Future<Map<String, double>> getBudgets() async {
    final data = await _loadData();
    return Map.unmodifiable(data.budgets);
  }

  Future<T> update<T>(
    T Function(List<TxnRecord> transactions, Map<String, double> budgets)
        change,
  ) {
    final operation = _writeQueue.then((_) async {
      final data = await _loadData();
      final transactions = List<TxnRecord>.of(data.transactions);
      final budgets = Map<String, double>.of(data.budgets);
      final result = change(transactions, budgets);
      final updated = _LedgerData(
        transactions: transactions,
        budgets: budgets,
        legacyCleanupPending: false,
      );
      await _writeData(updated);
      _data = updated;
      return result;
    });
    _writeQueue = operation.then<void>(
      (_) {},
      onError: (Object error, StackTrace stackTrace) {},
    );
    return operation;
  }

  Future<_LedgerData> _loadData() async {
    if (_data != null) return _data!;
    final future = _loadFuture ??= _readData();
    try {
      final data = await future;
      _data = data;
      return data;
    } catch (_) {
      if (identical(_loadFuture, future)) _loadFuture = null;
      rethrow;
    }
  }

  Future<_LedgerData> _readData() async {
    final contents = await _persistence.read();
    if (contents != null) {
      final decoded = jsonDecode(contents);
      if (decoded is! Map<String, dynamic> || decoded['version'] != 1) {
        throw const FormatException('Unsupported local ledger data format.');
      }
      final state = _LedgerData.fromJson(decoded);
      if (state.legacyCleanupPending) {
        await _legacyDatabase.deleteLegacyDatabase();
        final cleanState = state.copyWith(legacyCleanupPending: false);
        await _writeData(cleanState);
        return cleanState;
      }
      return state;
    }

    final legacy = await _legacyDatabase.readLegacyData();
    final transactions =
        legacy?.transactions.map(TxnRecord.fromMap).toList() ?? <TxnRecord>[];
    final budgets = Map<String, double>.of(_defaultBudgets)
      ..addAll(legacy?.budgets ?? const {});
    var state = _LedgerData(
      transactions: transactions,
      budgets: budgets,
      legacyCleanupPending: legacy != null,
    );
    await _writeData(state);
    if (state.legacyCleanupPending) {
      await _legacyDatabase.deleteLegacyDatabase();
      state = state.copyWith(legacyCleanupPending: false);
      await _writeData(state);
    }
    return state;
  }

  Future<void> _writeData(_LedgerData data) async {
    await _persistence.write(jsonEncode(data.toJson()));
  }
}

class _LedgerData {
  final List<TxnRecord> transactions;
  final Map<String, double> budgets;
  final bool legacyCleanupPending;

  const _LedgerData({
    required this.transactions,
    required this.budgets,
    required this.legacyCleanupPending,
  });

  factory _LedgerData.fromJson(Map<String, dynamic> json) {
    final transactionData = json['transactions'];
    final budgetData = json['budgets'];
    if (transactionData is! List || budgetData is! Map<String, dynamic>) {
      throw const FormatException('Invalid local ledger data.');
    }
    return _LedgerData(
      transactions: transactionData.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Invalid transaction in local ledger.');
        }
        return TxnRecord.fromMap(item);
      }).toList(),
      budgets: {
        for (final entry in budgetData.entries)
          entry.key: (entry.value as num).toDouble(),
      },
      legacyCleanupPending: json['legacyCleanupPending'] == true,
    );
  }

  _LedgerData copyWith({bool? legacyCleanupPending}) => _LedgerData(
        transactions: transactions,
        budgets: budgets,
        legacyCleanupPending: legacyCleanupPending ?? this.legacyCleanupPending,
      );

  Map<String, Object?> toJson() => {
        'version': 1,
        'transactions':
            transactions.map((transaction) => transaction.toMap()).toList(),
        'budgets': budgets,
        'legacyCleanupPending': legacyCleanupPending,
      };
}
