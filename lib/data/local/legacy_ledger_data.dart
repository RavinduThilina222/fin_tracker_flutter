class LegacyLedgerData {
  final List<Map<String, Object?>> transactions;
  final Map<String, double> budgets;

  const LegacyLedgerData({
    required this.transactions,
    required this.budgets,
  });
}
