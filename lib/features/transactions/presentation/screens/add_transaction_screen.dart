import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../data/transaction_repository.dart';
import '../../domain/transaction_model.dart';

class AddTransactionScreen extends StatefulWidget {
  final TxnRecord? existing;
  const AddTransactionScreen({super.key, this.existing});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = TransactionRepository();

  late TransactionType _type;
  late TextEditingController _amountCtrl;
  late TextEditingController _noteCtrl;
  late String _category;
  late String _bucket;
  late DateTime _date;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _type = existing?.type ?? TransactionType.expense;
    _amountCtrl = TextEditingController(
        text: existing != null ? existing.amount.toString() : '');
    _noteCtrl = TextEditingController(text: existing?.note ?? '');
    _category = existing?.category ?? AppConstants.categories.first;
    _bucket = existing?.bucket ?? AppConstants.buckets.first;
    _date = existing?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    final record = TxnRecord(
      id: widget.existing?.id,
      type: _type,
      amount: double.parse(_amountCtrl.text.trim()),
      category: _category,
      bucket: _bucket,
      date: _date,
      note: _noteCtrl.text.trim(),
    );
    try {
      if (widget.existing == null) {
        await _repo.insert(record);
      } else {
        await _repo.update(record);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save transaction: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = _type == TransactionType.income;
    final accent = isIncome ? AppTheme.positive : AppTheme.negative;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New transaction' : 'Edit entry'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text(
              widget.existing == null
                  ? 'Capture it while it is fresh.'
                  : 'Update the details of this entry.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppTheme.secondaryText),
            ),
            const SizedBox(height: 22),
            SegmentedButton<TransactionType>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: TransactionType.expense,
                  icon: Icon(Icons.arrow_upward_rounded),
                  label: Text('Expense'),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  icon: Icon(Icons.arrow_downward_rounded),
                  label: Text('Income'),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (selection) =>
                  setState(() => _type = selection.first),
            ),
            const SizedBox(height: 24),
            Text(
              'AMOUNT',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppTheme.secondaryText,
                    letterSpacing: 1,
                    fontSize: 10,
                  ),
            ),
            const SizedBox(height: 9),
            TextFormField(
              controller: _amountCtrl,
              autofocus: widget.existing == null,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: accent,
                    fontSize: 29,
                  ),
              decoration: InputDecoration(
                prefixText: 'LKR  ',
                prefixStyle: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
                hintText: '0.00',
              ),
              validator: (value) {
                final amount = double.tryParse((value ?? '').trim());
                if (amount == null || amount <= 0) {
                  return 'Enter an amount greater than zero';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            Text(
              'DETAILS',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppTheme.secondaryText,
                    letterSpacing: 1,
                    fontSize: 10,
                  ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _category,
              items: AppConstants.categories
                  .map((category) => DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      ))
                  .toList(),
              onChanged: (value) =>
                  setState(() => _category = value ?? _category),
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_outlined),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _bucket,
              items: AppConstants.buckets
                  .map((bucket) => DropdownMenuItem(
                        value: bucket,
                        child: Text(bucket),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _bucket = value ?? _bucket),
              decoration: const InputDecoration(
                labelText: 'Budget bucket',
                prefixIcon: Icon(Icons.donut_small_rounded),
              ),
            ),
            const SizedBox(height: 12),
            Material(
              color: AppTheme.elevatedSurface,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: _pickDate,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_month_rounded,
                          color: AppTheme.accent),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Date',
                              style: TextStyle(
                                color: AppTheme.secondaryText,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              Formatters.shortDate(_date),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          color: AppTheme.secondaryText),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteCtrl,
              maxLines: 3,
              minLines: 1,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(_saving ? 'Saving...' : 'Save transaction'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }
}
