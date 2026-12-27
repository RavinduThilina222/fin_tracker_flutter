import 'package:flutter_test/flutter_test.dart';
import 'package:fin_tracker_flutter/features/transactions/domain/transaction_model.dart';

void main() {
  test('BudgetSummary computes balance accurately', () {
    const summary = BudgetSummary(
      income: 100000,
      expense: 65000,
      bucketSpend: {'Needs': 40000, 'Wants': 15000, 'Savings': 10000},
    );
    expect(summary.balance, 35000);
  });
}
