import 'legacy_database_stub.dart'
    if (dart.library.io) 'legacy_database_io.dart' as platform;
import 'legacy_ledger_data.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Future<LegacyLedgerData?> readLegacyData() => platform.readLegacyData();

  Future<void> deleteLegacyDatabase() => platform.deleteLegacyDatabase();
}
