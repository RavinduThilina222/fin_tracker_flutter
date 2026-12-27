import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fin_tracker_flutter/data/export/csv_importer.dart';
import 'package:fin_tracker_flutter/features/transactions/domain/transaction_model.dart';

void main() {
  const csv = '''
ID,Type,Amount,Category,Bucket,Date,Note
12,expense,1250.50,Groceries & Transit,Needs,2026-12-03,"Market, bus"
13,income,95000,Salary / Income,Savings,2026-12-05,Monthly salary
''';

  test('parses FinTracker CSV rows and ignores external IDs', () {
    final transactions = CsvImporter.parse(csv);

    expect(transactions, hasLength(2));
    expect(transactions.first.id, isNull);
    expect(transactions.first.type, TransactionType.expense);
    expect(transactions.first.amount, 1250.5);
    expect(transactions.first.note, 'Market, bus');
    expect(transactions.last.type, TransactionType.income);
  });

  test('bundled sample CSV can be parsed for import', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final sample =
        await rootBundle.loadString('assets/sample_transactions.csv');

    expect(CsvImporter.parse(sample), hasLength(7));
  });

  test('rejects an invalid row with its row number', () {
    expect(
      () => CsvImporter.parse('''
Type,Amount,Category,Bucket,Date
expense,not-a-number,Groceries & Transit,Needs,2026-12-03
'''),
      throwsA(
        isA<CsvImportException>().having((error) => error.row, 'row', 2),
      ),
    );
  });
}
