import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../transactions/data/transaction_repository.dart';
import '../../../transactions/domain/transaction_model.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onDataChanged;
  const DashboardScreen({super.key, required this.onDataChanged});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _repo = TransactionRepository();
  late Future<(BudgetSummary, List<TxnRecord>)> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<(BudgetSummary, List<TxnRecord>)> _load() async {
    final summary = await _repo.getMonthSummary(DateTime.now());
    final recent = await _repo.getAll();
    return (summary, recent.take(5).toList());
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppTheme.accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                color: AppTheme.accent,
                size: 20,
              ),
            ),
            const SizedBox(width: 11),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('FinTracker'),
                SizedBox(height: 2),
                Text(
                  'PERSONAL FINANCE',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 1.25,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.secondaryText,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 20),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
            ),
            child: Text(
              DateFormat('MMM yyyy').format(DateTime.now()),
              style: textTheme.labelLarge?.copyWith(
                color: AppTheme.secondaryText,
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<(BudgetSummary, List<TxnRecord>)>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Could not load your overview: ${snapshot.error}'),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final (summary, recent) = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 112),
            children: [
              Text(
                'Your money, in focus.',
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                'Here is how things are looking this month.',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppTheme.secondaryText,
                ),
              ),
              const SizedBox(height: 22),
              _BalanceHero(summary: summary),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent activity', style: textTheme.titleLarge),
                  Text(
                    '${recent.length} latest',
                    style: textTheme.labelLarge?.copyWith(
                      color: AppTheme.secondaryText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (recent.isEmpty)
                const _EmptyActivity()
              else
                ...recent.map((transaction) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _RecentActivityTile(transaction: transaction),
                    )),
            ],
          );
        },
      ),
    );
  }
}

class _BalanceHero extends StatelessWidget {
  const _BalanceHero({required this.summary});

  final BudgetSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1D4D8F), Color(0xFF173466), Color(0xFF132949)],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accent.withValues(alpha: 0.12),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_rounded,
                color: Color(0xFFBBD2FF),
                size: 18,
              ),
              const SizedBox(width: 9),
              Text(
                'MONTHLY NET BALANCE',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: const Color(0xFFD0DFFF),
                      letterSpacing: 1.1,
                      fontSize: 10,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            Formatters.money(summary.balance),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: Colors.white,
                  fontSize: 30,
                  letterSpacing: -0.8,
                ),
          ),
          const SizedBox(height: 23),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.16)),
          const SizedBox(height: 17),
          Row(
            children: [
              Expanded(
                child: _BalanceMetric(
                  label: 'INCOME',
                  amount: summary.income,
                  icon: Icons.south_west_rounded,
                  color: AppTheme.positive,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BalanceMetric(
                  label: 'SPENDING',
                  amount: summary.expense,
                  icon: Icons.north_east_rounded,
                  color: const Color(0xFFFFB19B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceMetric extends StatelessWidget {
  const _BalanceMetric({
    required this.label,
    required this.amount,
    required this.icon,
    required this.color,
  });

  final String label;
  final double amount;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFFBBD2FF),
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                Formatters.money(amount),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RecentActivityTile extends StatelessWidget {
  const _RecentActivityTile({required this.transaction});

  final TxnRecord transaction;

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final color = isIncome ? AppTheme.positive : AppTheme.negative;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.045)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              isIncome ? Icons.south_west_rounded : Icons.north_east_rounded,
              color: color,
              size: 19,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${transaction.bucket}  ·  ${Formatters.shortDate(transaction.date)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.secondaryText,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${isIncome ? '+' : '−'}${Formatters.money(transaction.amount)}',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _EmptyActivity extends StatelessWidget {
  const _EmptyActivity();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_rounded,
            size: 30,
            color: AppTheme.accent.withValues(alpha: 0.9),
          ),
          const SizedBox(height: 12),
          Text('Your ledger starts here',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 5),
          Text(
            'Add an income or expense to see your activity.',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: AppTheme.secondaryText),
          ),
        ],
      ),
    );
  }
}
