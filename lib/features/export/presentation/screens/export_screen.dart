import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/export/csv_exporter.dart';
import '../../../../data/export/csv_file_reader.dart';
import '../../../../data/export/csv_importer.dart';
import '../../../transactions/data/transaction_repository.dart';

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key, required this.onDataChanged});

  final VoidCallback onDataChanged;

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  final _repo = TransactionRepository();
  String? _status;
  bool _busy = false;
  bool _success = false;

  Future<void> _export() async {
    setState(() {
      _busy = true;
      _status = null;
      _success = false;
    });
    try {
      final transactions = await _repo.getAll();
      await CsvExporter.exportAndShare(transactions);
      if (mounted) {
        setState(() {
          _status = 'Shared CSV export for ${transactions.length} records.';
          _success = true;
        });
      }
    } catch (error) {
      if (mounted) setState(() => _status = 'Export failed: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importExternalCsv() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['csv'],
        withData: true,
      );
      if (result == null) return;
      final file = result.files.single;
      final bytes = await readPickedCsv(file);
      if (bytes == null) {
        throw StateError('Could not read the selected CSV file.');
      }
      await _confirmAndImport(utf8.decode(bytes), file.name);
    } catch (error) {
      if (mounted) {
        setState(() {
          _status = 'Import failed: $error';
          _success = false;
        });
      }
    }
  }

  Future<void> _importSampleCsv() async {
    try {
      final content =
          await rootBundle.loadString('assets/sample_transactions.csv');
      await _confirmAndImport(content, 'sample_transactions.csv');
    } catch (error) {
      if (mounted) {
        setState(() {
          _status = 'Sample import failed: $error';
          _success = false;
        });
      }
    }
  }

  Future<void> _confirmAndImport(String content, String fileName) async {
    final transactions = CsvImporter.parse(content);
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Import transactions?'),
        content: Text(
          '${transactions.length} transactions from "$fileName" will be '
          'added to your ledger. Existing entries will remain unchanged.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _busy = true;
      _status = null;
      _success = false;
    });
    try {
      final count = await _repo.insertAll(transactions);
      widget.onDataChanged();
      if (mounted) {
        setState(() {
          _status = 'Imported $count transactions from "$fileName".';
          _success = true;
        });
      }
    } catch (error) {
      if (mounted) setState(() => _status = 'Import failed: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Import & export'),
            SizedBox(height: 2),
            Text(
              'YOUR DATA, ALWAYS YOURS',
              style: TextStyle(
                fontSize: 9,
                letterSpacing: 1.1,
                fontWeight: FontWeight.w700,
                color: AppTheme.secondaryText,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 112),
        children: [
          Text('Bring your data with you.', style: textTheme.headlineMedium),
          const SizedBox(height: 7),
          Text(
            'Move transactions in and out of your personal ledger.',
            style: textTheme.bodyMedium?.copyWith(
              color: AppTheme.secondaryText,
            ),
          ),
          const SizedBox(height: 22),
          _ImportCard(
            busy: _busy,
            onImport: _importExternalCsv,
            onTrySample: _importSampleCsv,
          ),
          if (_status != null) ...[
            const SizedBox(height: 14),
            _StatusCard(status: _status!, success: _success),
          ],
          const SizedBox(height: 25),
          Text('Export your ledger', style: textTheme.titleLarge),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1A477C), Color(0xFF132949)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _FeatureIcon(icon: Icons.file_download_outlined),
                const SizedBox(height: 16),
                Text(
                  'CSV ledger export',
                  style: textTheme.titleLarge?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 7),
                Text(
                  'Share a spreadsheet-friendly copy of your income and expenses.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFFD1DDF0),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _export,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF153967),
                    ),
                    icon: _busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.ios_share_rounded),
                    label: Text(_busy ? 'Working...' : 'Export CSV'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('A few things to know', style: textTheme.titleLarge),
          const SizedBox(height: 13),
          const _ExportInfoRow(
            icon: Icons.phone_android_rounded,
            title: 'Stored on your device',
            detail: 'Your ledger remains local and private.',
          ),
          const SizedBox(height: 9),
          const _ExportInfoRow(
            icon: Icons.table_chart_outlined,
            title: 'Easy to open',
            detail: 'CSV files work with common spreadsheet apps.',
          ),
        ],
      ),
    );
  }
}

class _ImportCard extends StatelessWidget {
  const _ImportCard({
    required this.busy,
    required this.onImport,
    required this.onTrySample,
  });

  final bool busy;
  final VoidCallback onImport;
  final VoidCallback onTrySample;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _FeatureIcon(
            icon: Icons.file_open_rounded,
            color: AppTheme.accent,
          ),
          const SizedBox(height: 16),
          Text('Import a CSV', style: textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            'Add rows using the FinTracker CSV columns: Type, Amount, '
            'Category, Bucket, Date, and optional Note.',
            style: textTheme.bodySmall?.copyWith(
              color: AppTheme.secondaryText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: busy ? null : onImport,
              icon: const Icon(Icons.folder_open_rounded),
              label: const Text('Choose CSV file'),
            ),
          ),
          const SizedBox(height: 9),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: busy ? null : onTrySample,
              icon: const Icon(Icons.science_outlined),
              label: const Text('Try the sample CSV'),
            ),
          ),
          const SizedBox(height: 9),
          Text(
            'Imports are appended; your existing transactions are kept.',
            style: textTheme.bodySmall?.copyWith(
              color: AppTheme.secondaryText,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureIcon extends StatelessWidget {
  const _FeatureIcon({
    required this.icon,
    this.color = AppTheme.positive,
  });

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.status, required this.success});

  final String status;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final color = success ? AppTheme.positive : AppTheme.negative;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            success
                ? Icons.check_circle_outline_rounded
                : Icons.error_outline_rounded,
            color: color,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              status,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExportInfoRow extends StatelessWidget {
  const _ExportInfoRow({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.045)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.accent, size: 21),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 3),
                Text(
                  detail,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.secondaryText,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
