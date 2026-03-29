class AppConstants {
  AppConstants._();

  // App
  static const String appName = 'Recipe Scanner';
  static const String appVersion = '1.0.0';

  /// Python FastAPI receipt scanner (`uvicorn api:app --host 0.0.0.0 --port 8000`).
  /// iOS Simulator / desktop: `http://127.0.0.1:8000`
  /// Android Emulator: `http://10.0.2.2:8000`
  /// Physical device: your machine LAN IP, e.g. `http://192.168.1.10:8000`
  static const String receiptScannerBaseUrl = String.fromEnvironment(
    'RECEIPT_API_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  // API
  static const String baseUrl = 'https://api.spoonacular.com';
  static const Duration connectTimeout = Duration(seconds: 45);
  static const Duration receiveTimeout = Duration(seconds: 120);

  // Pagination
  static const int pageSize = 20;

  // Scanner
  static const int scanDebounceMs = 500;

  // Cache
  static const Duration cacheDuration = Duration(days: 7);
}
