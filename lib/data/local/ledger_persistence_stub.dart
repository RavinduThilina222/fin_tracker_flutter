import 'ledger_persistence_contract.dart';

LedgerPersistence createLedgerPersistence() => _UnsupportedLedgerPersistence();

class _UnsupportedLedgerPersistence implements LedgerPersistence {
  @override
  Future<String?> read() => throw UnsupportedError(
        'Local ledger storage is not supported on this platform.',
      );

  @override
  Future<void> write(String json) => throw UnsupportedError(
        'Local ledger storage is not supported on this platform.',
      );
}
