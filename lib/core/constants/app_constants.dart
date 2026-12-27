class AppConstants {
  static const String appName = 'FinTracker';
  static const String legacyDbName = 'fin_tracker.db';
  static const String localDataFileName = 'fin_tracker_data.json';
  static const String localDataStorageKey = 'fin_tracker_data';
  static const String pinStorageKey = 'app_lock_pin';
  static const String biometricEnabledKey = 'biometric_enabled';
  static const String currencyKey = 'base_currency';

  static const List<String> buckets = ['Needs', 'Wants', 'Savings'];
  static const List<String> categories = [
    'Housing & Bills',
    'Groceries & Transit',
    'Dining & Leisure',
    'Utilities',
    'Salary / Income',
    'Investments',
    'Other',
  ];
}
