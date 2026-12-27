# FinTracker (Flutter)

Personal financial tracking app structured for **COM640 - Advanced Mobile Development (Assignment 2)**.

## Features
- Local JSON-file persistence on native platforms and browser local storage on web for transactions and 5:3:2 budget buckets (`Needs`, `Wants`, `Savings`), with automatic import of existing SQLite data where supported
- CSV import from external files, a bundled sample CSV to try, and CSV export
- App lock via PIN (`flutter_secure_storage`) and biometrics (`local_auth`)
- CSV export & share (`csv` + `share_plus`)
- Material 3 UI with Dashboard, Ledger, Budgets, Export, and Settings screens

## Running Locally
1. Create the platform runner folders if needed:
   ```bash
   flutter create .
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run tests and launch:
   ```bash
   flutter test
   flutter run
   ```
