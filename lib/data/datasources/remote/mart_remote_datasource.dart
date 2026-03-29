import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;

import '../../../core/errors/exceptions.dart';
import '../../../domain/entities/mart.dart';

abstract class MartRemoteDatasource {
  Future<List<Mart>> getMarts();

  Future<Mart> createMart({
    required String name,
    required String description,
    Uint8List? logoBytes,
    String? logoFilename,
  });
}

class MartRemoteDatasourceImpl implements MartRemoteDatasource {
  MartRemoteDatasourceImpl({required this.dio});

  final Dio dio;

  @override
  Future<List<Mart>> getMarts() async {
    try {
      final response = await dio.get<Map<String, dynamic>>('/marts');
      final data = response.data;
      if (data == null) {
        throw const ServerException(message: 'Empty response from server');
      }
      final raw = data['marts'] as List<dynamic>? ?? [];
      return raw
          .map((e) => Mart.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  @override
  Future<Mart> createMart({
    required String name,
    required String description,
    Uint8List? logoBytes,
    String? logoFilename,
  }) async {
    try {
      final map = <String, dynamic>{
        'name': name,
        'description': description,
      };
      if (logoBytes != null && logoBytes.isNotEmpty) {
        final fn = (logoFilename != null && logoFilename.trim().isNotEmpty)
            ? p.basename(logoFilename.trim())
            : 'logo.png';
        map['logo'] = MultipartFile.fromBytes(
          logoBytes,
          filename: fn.isNotEmpty ? fn : 'logo.png',
        );
      }
      final response = await dio.post<Map<String, dynamic>>(
        '/marts',
        data: FormData.fromMap(map),
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException(message: 'Empty response from server');
      }
      return Mart.fromJson(data);
    } on DioException catch (e) {
      throw _mapDio(e);
    }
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
          'Could not reach the API. Check RECEIPT_API_URL / your network (use host IP on a device).';
    }
    return ServerException(message: message, statusCode: status);
  }
}
