import 'package:dio/dio.dart';

import '../../../core/errors/exceptions.dart';
import '../../../domain/entities/auth_session.dart';

abstract class AuthRemoteDatasource {
  Future<AuthSession> register({
    required String username,
    required String email,
    required String password,
  });

  Future<AuthSession> login({
    required String email,
    required String password,
  });

  Future<void> logout({required String accessToken});
}

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  AuthRemoteDatasourceImpl({required this.dio});

  final Dio dio;

  @override
  Future<AuthSession> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/auth/register',
        data: {
          'username': username,
          'email': email,
          'password': password,
        },
      );
      return _parseAuth(response.data);
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );
      return _parseAuth(response.data);
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  @override
  Future<void> logout({required String accessToken}) async {
    try {
      await dio.post<void>(
        '/auth/logout',
        options: Options(
          headers: {'Authorization': 'Bearer $accessToken'},
        ),
      );
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  AuthSession _parseAuth(Map<String, dynamic>? data) {
    if (data == null) {
      throw const ServerException(message: 'Empty response from server');
    }
    final user = data['user'] as Map<String, dynamic>?;
    final token = data['access_token'] as String?;
    if (user == null || token == null || token.isEmpty) {
      throw const ServerException(message: 'Invalid auth response');
    }
    return AuthSession(
      id: user['id'] as String? ?? '',
      email: user['email'] as String? ?? '',
      username: user['username'] as String? ?? '',
      accessToken: token,
    );
  }

  ServerException _mapDio(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;
    String message = e.message ?? 'Request failed';
    if (data is Map && data['detail'] != null) {
      final d = data['detail'];
      if (d is String) {
        message = d;
      } else if (d is List && d.isNotEmpty) {
        final first = d.first;
        if (first is Map && first['msg'] != null) {
          message = '${first['msg']}';
        } else {
          message = '$d';
        }
      }
    } else if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      message = 'Connection timed out. Is the receipt API running?';
    } else if (e.type == DioExceptionType.connectionError) {
      message =
          'Could not reach the API. Check RECEIPT_API_URL / your network.';
    }
    return ServerException(message: message, statusCode: status);
  }
}
