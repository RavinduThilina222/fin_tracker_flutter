import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/utils/formatters.dart';
import '../../features/transactions/domain/transaction_model.dart';

class CsvExporter {
  static Future<void> exportAndShare(List<TxnRecord> txns) async {
    final rows = <List<dynamic>>[
      ['ID', 'Type', 'Amount', 'Category', 'Bucket', 'Date', 'Note'],
      ...txns.map((t) => [
            t.id ?? '',
            t.type.name,
            t.amount.toStringAsFixed(2),
            t.category,
            t.bucket,
            Formatters.isoDate(t.date),
            t.note,
          ]),
    ];

    final csvData = const ListToCsvConverter().convert(rows);
    final file = XFile.fromData(
      Uint8List.fromList(utf8.encode(csvData)),
      mimeType: 'text/csv',
      name: 'fintracker_export.csv',
    );
    await Share.shareXFiles([file], text: 'FinTracker Ledger Export');
  }
}
