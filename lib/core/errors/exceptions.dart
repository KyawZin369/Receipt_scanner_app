/// Thrown when the remote API returns a non-2xx status code.
class ServerException implements Exception {
  final String message;
  final int? statusCode;
  const ServerException({this.message = 'Server error', this.statusCode});

  @override
  String toString() => 'ServerException($statusCode): $message';
}

/// Thrown when a Hive read/write operation fails.
class CacheException implements Exception {
  final String message;
  const CacheException({this.message = 'Cache error'});

  @override
  String toString() => 'CacheException: $message';
}

/// Thrown when there is no internet connection.
class NetworkException implements Exception {
  final String message;
  const NetworkException({this.message = 'No internet connection'});

  @override
  String toString() => 'NetworkException: $message';
}

/// Thrown when a required permission is not granted.
class PermissionException implements Exception {
  final String message;
  const PermissionException({this.message = 'Permission denied'});

  @override
  String toString() => 'PermissionException: $message';
}

/// Thrown when barcode/QR or OCR scanning fails.
class ScanException implements Exception {
  final String message;
  const ScanException({this.message = 'Scan failed'});

  @override
  String toString() => 'ScanException: $message';
}
