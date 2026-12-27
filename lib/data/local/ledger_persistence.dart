import 'ledger_persistence_contract.dart';
import 'ledger_persistence_stub.dart'
    if (dart.library.io) 'ledger_persistence_file.dart'
    if (dart.library.js_interop) 'ledger_persistence_web.dart' as platform;

export 'ledger_persistence_contract.dart';

LedgerPersistence createLedgerPersistence() =>
    platform.createLedgerPersistence();
