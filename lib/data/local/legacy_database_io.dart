import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';
import 'legacy_ledger_data.dart';

Future<LegacyLedgerData?> readLegacyData() async {
  if (!_supportsLegacySqlite) return null;
  final dbPath = await getDatabasesPath();
  final path = p.join(dbPath, AppConstants.legacyDbName);
  if (!await databaseExists(path)) return null;

  final db = await openDatabase(path, readOnly: true);
  try {
    final transactions = await db.query('transactions_tbl');
    final budgetRows = await db.query('budgets_tbl');
    return LegacyLedgerData(
      transactions: transactions,
      budgets: {
        for (final row in budgetRows)
          row['bucket'] as String: (row['monthly_limit'] as num).toDouble(),
      },
    );
  } finally {
    await db.close();
  }
}

Future<void> deleteLegacyDatabase() async {
  if (!_supportsLegacySqlite) return;
  final dbPath = await getDatabasesPath();
  final path = p.join(dbPath, AppConstants.legacyDbName);
  if (await databaseExists(path)) await deleteDatabase(path);
}

bool get _supportsLegacySqlite =>
    Platform.isAndroid || Platform.isIOS || Platform.isMacOS;
