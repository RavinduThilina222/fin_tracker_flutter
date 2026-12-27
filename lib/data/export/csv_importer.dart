import 'package:csv/csv.dart';

import '../../core/constants/app_constants.dart';
import '../../features/transactions/domain/transaction_model.dart';

class CsvImporter {
  const CsvImporter._();

  static List<TxnRecord> parse(String content) {
    if (content.trim().isEmpty) {
      throw const FormatException('The CSV file is empty.');
    }

    final rows = const CsvToListConverter(shouldParseNumbers: false)
        .convert(content.trim());
    if (rows.isEmpty) {
      throw const FormatException('The CSV file has no header row.');
    }

    final headers = rows.first
        .map((value) =>
            value.toString().replaceFirst('\uFEFF', '').trim().toLowerCase())
        .toList();
    if (headers.toSet().length != headers.length) {
      throw const FormatException('The CSV file contains duplicate columns.');
    }

    final columns = {
      for (var i = 0; i < headers.length; i++) headers[i]: i,
    };
    const requiredColumns = ['type', 'amount', 'category', 'bucket', 'date'];
    final missingColumns = requiredColumns
        .where((column) => !columns.containsKey(column))
        .toList();
    if (missingColumns.isNotEmpty) {
      throw FormatException(
        'Missing required columns: ${missingColumns.join(', ')}.',
      );
    }

    final transactions = <TxnRecord>[];
    for (var rowIndex = 1; rowIndex < rows.length; rowIndex++) {
      final row = rows[rowIndex];
      if (row.every((value) => value.toString().trim().isEmpty)) continue;
      final rowNumber = rowIndex + 1;

      String value(String column) {
        final index = columns[column];
        if (index == null || index >= row.length) return '';
        return row[index].toString().trim();
      }

      final typeName = value('type').toLowerCase();
      final type = switch (typeName) {
        'income' => TransactionType.income,
        'expense' => TransactionType.expense,
        _ => throw CsvImportException(
            rowNumber,
            'Type must be "income" or "expense".',
          ),
      };
      final amount = double.tryParse(value('amount'));
      if (amount == null || !amount.isFinite || amount <= 0) {
        throw CsvImportException(
            rowNumber, 'Amount must be greater than zero.');
      }
      final category = value('category');
      if (!AppConstants.categories.contains(category)) {
        throw CsvImportException(rowNumber, 'Unknown category "$category".');
      }
      final bucket = value('bucket');
      if (!AppConstants.buckets.contains(bucket)) {
        throw CsvImportException(rowNumber, 'Unknown budget bucket "$bucket".');
      }
      final date = DateTime.tryParse(value('date'));
      if (date == null) {
        throw CsvImportException(rowNumber, 'Date must use YYYY-MM-DD format.');
      }

      transactions.add(
        TxnRecord(
          type: type,
          amount: amount,
          category: category,
          bucket: bucket,
          date: date,
          note: value('note'),
        ),
      );
    }

    if (transactions.isEmpty) {
      throw const FormatException('The CSV file contains no transactions.');
    }
    return transactions;
  }
}

class CsvImportException implements Exception {
  const CsvImportException(this.row, this.message);

  final int row;
  final String message;

  @override
  String toString() => 'CSV row $row: $message';
}
