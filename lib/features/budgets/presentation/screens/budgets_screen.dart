import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../transactions/data/transaction_repository.dart';

class BudgetsScreen extends StatefulWidget {
  final VoidCallback onDataChanged;
  const BudgetsScreen({super.key, required this.onDataChanged});

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> {
  final _repo = TransactionRepository();
  Map<String, double> _limits = {};
  Map<String, double> _spend = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final limits = await _repo.getBudgetLimits();
      final summary = await _repo.getMonthSummary(DateTime.now());
      if (mounted) {
        setState(() {
          _limits = limits;
          _spend = summary.bucketSpend;
          _loading = false;
          _error = null;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = error.toString();
        });
      }
    }
  }

  Future<void> _editLimit(String bucket) async {
    final controller = TextEditingController(
      text: (_limits[bucket] ?? 0).toStringAsFixed(0),
    );
    try {
      final value = await showDialog<double>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('$bucket monthly limit'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Monthly amount',
              prefixIcon: Icon(Icons.payments_outlined),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final amount = double.tryParse(controller.text.trim());
                if (amount != null && amount >= 0) {
                  Navigator.pop(dialogContext, amount);
                }
              },
              child: const Text('Save limit'),
            ),
          ],
        ),
      );
      if (value != null) {
        await _repo.setBudgetLimit(bucket, value);
        widget.onDataChanged();
        await _load();
      }
    } finally {
      controller.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Budgets')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Could not load your budgets: $_error'),
          ),
        ),
      );
    }

    final totalLimit = AppConstants.buckets.fold<double>(
      0,
      (total, bucket) => total + (_limits[bucket] ?? 0),
    );
    final totalSpent = AppConstants.buckets.fold<double>(
      0,
      (total, bucket) => total + (_spend[bucket] ?? 0),
    );
    final overallRatio = totalLimit == 0
        ? (totalSpent == 0 ? 0.0 : 1.0)
        : (totalSpent / totalLimit).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Budgets'),
            SizedBox(height: 2),
            Text(
              'PLAN WITH PURPOSE',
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
          Text('Monthly plan',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(
            'Keep every part of your spending intentional.',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppTheme.secondaryText),
          ),
          const SizedBox(height: 22),
          _OverallBudgetCard(
            spent: totalSpent,
            limit: totalLimit,
            ratio: overallRatio,
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Your categories',
                  style: Theme.of(context).textTheme.titleLarge),
              Text(
                '${AppConstants.buckets.length} budgets',
                style: Theme.of(context)
                    .textTheme
                    .labelLarge
                    ?.copyWith(color: AppTheme.secondaryText),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...AppConstants.buckets.map(
            (bucket) => Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: _BudgetCard(
                bucket: bucket,
                spent: _spend[bucket] ?? 0,
                limit: _limits[bucket] ?? 0,
                onEdit: () => _editLimit(bucket),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverallBudgetCard extends StatelessWidget {
  const _OverallBudgetCard({
    required this.spent,
    required this.limit,
    required this.ratio,
  });

  final double spent;
  final double limit;
  final double ratio;

  @override
  Widget build(BuildContext context) {
    final remaining = limit - spent;
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF193D6D), Color(0xFF132A4A)],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'MONTHLY SPENDING',
                style: TextStyle(
                  color: Color(0xFFBDD0ED),
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
              Icon(
                Icons.pie_chart_rounded,
                color: AppTheme.accent.withValues(alpha: 0.95),
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 11),
          Text(
            Formatters.money(spent),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontSize: 29,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'of ${Formatters.money(limit)} total budget',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: const Color(0xFFBDD0ED)),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              valueColor: const AlwaysStoppedAnimation(AppTheme.positive),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.savings_outlined,
                  color: AppTheme.positive, size: 17),
              const SizedBox(width: 7),
              Text(
                remaining >= 0
                    ? '${Formatters.money(remaining)} remaining'
                    : '${Formatters.money(remaining.abs())} over budget',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({
    required this.bucket,
    required this.spent,
    required this.limit,
    required this.onEdit,
  });

  final String bucket;
  final double spent;
  final double limit;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final rawRatio = limit == 0 ? (spent == 0 ? 0.0 : 1.0) : spent / limit;
    final ratio = rawRatio.clamp(0.0, 1.0);
    final progressColor = rawRatio >= 1
        ? AppTheme.negative
        : rawRatio >= 0.75
            ? const Color(0xFFFFC66E)
            : AppTheme.positive;
    final icon = switch (bucket) {
      'Needs' => Icons.home_work_outlined,
      'Wants' => Icons.auto_awesome_outlined,
      _ => Icons.savings_outlined,
    };

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: progressColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: progressColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bucket,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 3),
                    Text(
                      '${Formatters.money(spent)} spent',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.secondaryText,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit $bucket budget',
                onPressed: onEdit,
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.elevatedSurface,
                  foregroundColor: AppTheme.secondaryText,
                ),
                icon: const Icon(Icons.edit_outlined, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.07),
              valueColor: AlwaysStoppedAnimation(progressColor),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(rawRatio * 100).round()}% used',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: progressColor,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                'Limit ${Formatters.money(limit)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.secondaryText,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
