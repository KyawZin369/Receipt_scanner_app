import 'package:dio/dio.dart';

import '../../../core/errors/exceptions.dart';
import '../../../domain/entities/income.dart';

abstract class IncomeRemoteDatasource {
  Future<List<Income>> getIncomes();

  Future<IncomeSummary> getSummary();

  Future<Income> addIncome({
    required String name,
    required String amount,
    required String recurrence,
    required String description,
  });
}

class IncomeRemoteDatasourceImpl implements IncomeRemoteDatasource {
  IncomeRemoteDatasourceImpl({required this.dio});

  final Dio dio;

  @override
  Future<List<Income>> getIncomes() async {
    try {
      final response = await dio.get<Map<String, dynamic>>('/incomes');
      final data = response.data;
      if (data == null) {
        throw const ServerException(message: 'Empty response from server');
      }
      final raw = data['incomes'] as List<dynamic>? ?? [];
      return raw
          .map((e) => Income.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  @override
  Future<IncomeSummary> getSummary() async {
    try {
      final response = await dio.get<Map<String, dynamic>>('/incomes/summary');
      final data = response.data;
      if (data == null) {
        throw const ServerException(message: 'Empty response from server');
      }
      return IncomeSummary.fromJson(data);
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  @override
  Future<Income> addIncome({
    required String name,
    required String amount,
    required String recurrence,
    required String description,
  }) async {
    try {
      final response = await dio.post<Map<String, dynamic>>(
        '/incomes',
        data: {
          'name': name,
          'amount': amount,
          'recurrence': recurrence,
          'description': description,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException(message: 'Empty response from server');
      }
      return Income.fromJson(data);
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  ServerException _mapDio(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;
    String message = e.message ?? 'Request failed';
    if (status == 404) {
      message =
          'The server has no income endpoints yet (404). Restart or update the Python API so it exposes /incomes and /incomes/summary.';
    } else if (data is Map && data['detail'] != null) {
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
          'Could not reach the API. Check RECEIPT_API_URL / your network (use host IP on a device).';
    }
    return ServerException(message: message, statusCode: status);
  }
}
