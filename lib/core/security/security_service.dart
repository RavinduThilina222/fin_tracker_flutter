import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import '../constants/app_constants.dart';

class SecurityService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final LocalAuthentication _localAuth = LocalAuthentication();

  Future<bool> hasPin() async {
    final pin = await _storage.read(key: AppConstants.pinStorageKey);
    return pin != null && pin.isNotEmpty;
  }

  Future<void> setPin(String pin) async {
    await _storage.write(key: AppConstants.pinStorageKey, value: pin);
  }

  Future<bool> verifyPin(String candidate) async {
    final saved = await _storage.read(key: AppConstants.pinStorageKey);
    return saved != null && saved == candidate;
  }

  Future<bool> isBiometricEnabled() async {
    final val = await _storage.read(key: AppConstants.biometricEnabledKey);
    return val == 'true';
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(
      key: AppConstants.biometricEnabledKey,
      value: enabled.toString(),
    );
  }

  Future<bool> authenticateBiometric() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final supported = await _localAuth.isDeviceSupported();
      if (!canCheck && !supported) return false;
      return await _localAuth.authenticate(
        localizedReason: 'Unlock FinTracker to view your ledger',
        options: const AuthenticationOptions(biometricOnly: true),
      );
    } catch (_) {
      return false;
    }
  }
}
