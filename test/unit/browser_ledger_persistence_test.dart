import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fin_tracker_flutter/data/local/ledger_persistence_web.dart';

void main() {
  test('stores and reloads the ledger JSON from browser storage', () async {
    SharedPreferences.setMockInitialValues({});
    final persistence = BrowserLedgerPersistence();

    expect(await persistence.read(), isNull);
    await persistence.write('{"version":1}');
    expect(await persistence.read(), '{"version":1}');
  });
}
