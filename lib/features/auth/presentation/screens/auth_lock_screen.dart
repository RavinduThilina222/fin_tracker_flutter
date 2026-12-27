import 'package:flutter/material.dart';

import '../../../../core/security/security_service.dart';
import '../../../../core/theme/app_theme.dart';

class AuthLockScreen extends StatefulWidget {
  final SecurityService security;
  final VoidCallback onUnlocked;

  const AuthLockScreen({
    super.key,
    required this.security,
    required this.onUnlocked,
  });

  @override
  State<AuthLockScreen> createState() => _AuthLockScreenState();
}

class _AuthLockScreenState extends State<AuthLockScreen> {
  final _pinController = TextEditingController();
  String? _error;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _tryBiometric();
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _tryBiometric() async {
    if (_checking) return;
    setState(() => _checking = true);
    try {
      if (await widget.security.isBiometricEnabled()) {
        final success = await widget.security.authenticateBiometric();
        if (success && mounted) {
          widget.onUnlocked();
          return;
        }
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _submitPin() async {
    final success = await widget.security.verifyPin(_pinController.text.trim());
    if (success) {
      widget.onUnlocked();
    } else {
      setState(() {
        _error = 'That PIN did not match. Try again.';
        _pinController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0D1D32), AppTheme.background],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF4B87F5), Color(0xFF2760BE)],
                        ),
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accent.withValues(alpha: 0.25),
                            blurRadius: 28,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text('Welcome back', style: textTheme.headlineMedium),
                    const SizedBox(height: 7),
                    Text(
                      'Unlock your personal finance space.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppTheme.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 27),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Enter your PIN', style: textTheme.titleLarge),
                          const SizedBox(height: 6),
                          Text(
                            'Your data is protected on this device.',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppTheme.secondaryText,
                            ),
                          ),
                          const SizedBox(height: 18),
                          TextField(
                            controller: _pinController,
                            keyboardType: TextInputType.number,
                            obscureText: true,
                            maxLength: 6,
                            onSubmitted: (_) => _submitPin(),
                            decoration: InputDecoration(
                              labelText: 'PIN',
                              errorText: _error,
                              prefixIcon:
                                  const Icon(Icons.lock_outline_rounded),
                              counterText: '',
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _checking ? null : _submitPin,
                              child: const Text('Unlock FinTracker'),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Center(
                            child: TextButton.icon(
                              onPressed: _checking ? null : _tryBiometric,
                              icon: _checking
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.fingerprint_rounded),
                              label: const Text('Use biometrics'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'FINANCIAL CLARITY, EVERY DAY',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppTheme.secondaryText,
                        letterSpacing: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
