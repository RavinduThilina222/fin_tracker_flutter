import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fin_tracker_flutter/data/local/app_database.dart';

void main() {
  test('skips SQLite legacy access on unsupported desktop platforms', () async {
    if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS) return;

    expect(await AppDatabase.instance.readLegacyData(), isNull);
    await AppDatabase.instance.deleteLegacyDatabase();
  });
}
