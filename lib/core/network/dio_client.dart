import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../auth/auth_session_notifier.dart';
import '../constants/app_constants.dart';
import '../constants/hive_constants.dart';
import '../utils/app_logger.dart';
import '../../data/models/user_model.dart';

class DioClient {
  DioClient._();

  static String _normalizedReceiptApiUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return trimmed;
    return trimmed.replaceFirst('0.0.0.0', '127.0.0.1');
  }

  static Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([_LoggingInterceptor(), _ErrorInterceptor()]);

    return dio;
  }

  /// Receipt scanner API (multipart + JSON). Adds Bearer token from Hive when logged in.
  static Dio createReceiptScannerClient({required Box<UserModel> userBox}) {
    final normalizedBaseUrl = _normalizedReceiptApiUrl(
      AppConstants.receiptScannerBaseUrl,
    );
    final dio = Dio(
      BaseOptions(
        baseUrl: normalizedBaseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        headers: {'Accept': 'application/json'},
      ),
    );

    dio.interceptors.addAll([
      _ReceiptAuthInterceptor(userBox),
      _LoggingInterceptor(),
      _ErrorInterceptor(),
    ]);

    return dio;
  }
}

class _ReceiptAuthInterceptor extends Interceptor {
  _ReceiptAuthInterceptor(this._box);

  final Box<UserModel> _box;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final u = _box.get(HiveConstants.sessionKey);
    final t = u?.accessToken;
    if (t != null && t.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $t';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      _box.delete(HiveConstants.sessionKey);
      if (GetIt.I.isRegistered<AuthSessionNotifier>()) {
        GetIt.I<AuthSessionNotifier>().notifySessionChanged();
      }
    }
    handler.next(err);
  }
}

class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.d('→ ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    AppLogger.d('← ${response.statusCode} ${response.requestOptions.uri}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.e(
      '✕ ${err.response?.statusCode} ${err.requestOptions.uri}',
      error: err,
    );
    handler.next(err);
  }
}

class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err);
  }
}
