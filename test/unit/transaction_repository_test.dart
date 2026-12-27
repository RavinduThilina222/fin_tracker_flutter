import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fin_tracker_flutter/core/constants/app_constants.dart';
import 'package:fin_tracker_flutter/data/local/ledger_persistence_file.dart';
import 'package:fin_tracker_flutter/data/local/local_ledger_store.dart';
import 'package:fin_tracker_flutter/features/transactions/data/transaction_repository.dart';
import 'package:fin_tracker_flutter/features/transactions/domain/transaction_model.dart';

void main() {
  late Directory directory;
  late TransactionRepository repository;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('fin_tracker_test');
    final dataFile = File(
      '${directory.path}${Platform.pathSeparator}'
      '${AppConstants.localDataFileName}',
    );
    await dataFile.writeAsString(jsonEncode({
      'version': 1,
      'transactions': [],
      'budgets': {'Needs': 50000, 'Wants': 30000, 'Savings': 20000},
      'legacyCleanupPending': false,
    }));
    repository = TransactionRepository(
      store: LocalLedgerStore(
        persistence: FileLedgerPersistence(
          documentsDirectoryProvider: () async => directory,
        ),
      ),
    );
  });

  tearDown(() async {
    await directory.delete(recursive: true);
  });

  test('persists transactions and budget limits in the local JSON file',
      () async {
    final id = await repository.insert(
      TxnRecord(
        type: TransactionType.expense,
        amount: 1250,
        category: 'Groceries',
        bucket: 'Needs',
        date: DateTime(2026, 12, 1),
      ),
    );
    await repository.setBudgetLimit('Needs', 60000);

    final reloadedRepository = TransactionRepository(
      store: LocalLedgerStore(
        persistence: FileLedgerPersistence(
          documentsDirectoryProvider: () async => directory,
        ),
      ),
    );
    final transactions = await reloadedRepository.getAll(query: 'groc');
    final budgets = await reloadedRepository.getBudgetLimits();

    expect(transactions, hasLength(1));
    expect(transactions.single.id, id);
    expect(transactions.single.amount, 1250);
    expect(budgets['Needs'], 60000);
  });

  test('appends imported records and assigns new local IDs', () async {
    final count = await repository.insertAll([
      TxnRecord(
        type: TransactionType.expense,
        amount: 500,
        category: 'Groceries & Transit',
        bucket: 'Needs',
        date: DateTime(2026, 12, 1),
      ),
      TxnRecord(
        type: TransactionType.income,
        amount: 1000,
        category: 'Salary / Income',
        bucket: 'Savings',
        date: DateTime(2026, 12, 2),
      ),
    ]);

    final imported = await repository.getAll();
    expect(count, 2);
    expect(imported.map((transaction) => transaction.id), [2, 1]);
  });
}
