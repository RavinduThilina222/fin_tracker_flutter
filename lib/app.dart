import 'package:flutter/material.dart';
import 'core/constants/app_constants.dart';
import 'core/security/security_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/screens/auth_lock_screen.dart';
import 'features/budgets/presentation/screens/budgets_screen.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'features/export/presentation/screens/export_screen.dart';
import 'features/settings/presentation/screens/settings_screen.dart';
import 'features/transactions/presentation/screens/add_transaction_screen.dart';
import 'features/transactions/presentation/screens/transactions_screen.dart';

class FinTrackerApp extends StatelessWidget {
  const FinTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: AppTheme.dark,
      debugShowCheckedModeBanner: false,
      home: const _LockGate(),
    );
  }
}

class _LockGate extends StatefulWidget {
  const _LockGate();

  @override
  State<_LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<_LockGate> {
  final _security = SecurityService();
  bool _unlocked = false;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    _checkLock();
  }

  Future<void> _checkLock() async {
    final hasPin = await _security.hasPin();
    if (!hasPin) {
      setState(() {
        _unlocked = true;
        _checking = false;
      });
      return;
    }
    setState(() => _checking = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!_unlocked) {
      return AuthLockScreen(
        security: _security,
        onUnlocked: () => setState(() => _unlocked = true),
      );
    }
    return const HomeShell();
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  int _refreshTick = 0;

  void _refresh() => setState(() => _refreshTick++);

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
          key: ValueKey('dash_$_refreshTick'), onDataChanged: _refresh),
      TransactionsScreen(
          key: ValueKey('tx_$_refreshTick'), onDataChanged: _refresh),
      BudgetsScreen(
          key: ValueKey('bud_$_refreshTick'), onDataChanged: _refresh),
      ExportScreen(onDataChanged: _refresh),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: pages[_index],
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-transaction',
        onPressed: () async {
          final saved = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
          if (saved == true) _refresh();
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add entry'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(
                  icon: Icon(Icons.grid_view_rounded), label: 'Home'),
              NavigationDestination(
                  icon: Icon(Icons.receipt_long_rounded), label: 'Ledger'),
              NavigationDestination(
                  icon: Icon(Icons.donut_large_rounded), label: 'Budgets'),
              NavigationDestination(
                  icon: Icon(Icons.ios_share_rounded), label: 'Export'),
              NavigationDestination(
                  icon: Icon(Icons.tune_rounded), label: 'Settings'),
            ],
          ),
        ),
      ),
    );
  }
}
