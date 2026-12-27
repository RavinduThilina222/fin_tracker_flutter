abstract interface class LedgerPersistence {
  Future<String?> read();
  Future<void> write(String json);
}
