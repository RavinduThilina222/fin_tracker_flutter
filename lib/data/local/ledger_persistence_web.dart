import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import 'ledger_persistence_contract.dart';

class BrowserLedgerPersistence implements LedgerPersistence {
  @override
  Future<String?> read() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(AppConstants.localDataStorageKey);
  }

  @override
  Future<void> write(String json) async {
    final preferences = await SharedPreferences.getInstance();
    final saved =
        await preferences.setString(AppConstants.localDataStorageKey, json);
    if (!saved) {
      throw StateError('Could not save the local ledger in browser storage.');
    }
  }
}

LedgerPersistence createLedgerPersistence() => BrowserLedgerPersistence();
