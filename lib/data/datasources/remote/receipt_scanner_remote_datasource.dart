import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;

import '../../../core/errors/exceptions.dart';
import '../../../domain/entities/scanned_receipt.dart';

abstract class ReceiptScannerRemoteDatasource {
  Future<ScannedReceipt> scanReceipt(String filePath);

  Future<List<ScannedReceipt>> getReceipts({String? martId});

  Future<void> submitExpense(ScannedReceipt receipt);
}

class ReceiptScannerRemoteDatasourceImpl
    implements ReceiptScannerRemoteDatasource {
  ReceiptScannerRemoteDatasourceImpl({required this.dio});

  final Dio dio;

  @override
  Future<ScannedReceipt> scanReceipt(String filePath) async {
    try {
      final filename = p.basename(filePath);
      final formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(
          filePath,
          filename: filename.isNotEmpty ? filename : 'receipt.jpg',
        ),
      });
      final response = await dio.post<Map<String, dynamic>>(
        '/scan/receipt',
        data: formData,
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException(message: 'Empty response from server');
      }
      return _parseReceipt(data);
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  @override
  Future<void> submitExpense(ScannedReceipt receipt) async {
    try {
      await dio.post<Map<String, dynamic>>(
        '/expenses',
        data: {
          'merchant': receipt.merchant,
          'date': receipt.date,
          'currency': receipt.currency,
          'subtotal': receipt.subtotal,
          'tax': receipt.tax,
          'image_url': receipt.imageUrl,
          if (receipt.martId.trim().isNotEmpty) 'mart_id': receipt.martId.trim(),
          'items': receipt.items
              .map(
                (e) => {
                  'product': e.product,
                  'price': e.price,
                  'price_with_currency': e.priceWithCurrency.isNotEmpty
                      ? e.priceWithCurrency
                      : e.price,
                  'needs_review': e.needsReview,
                },
              )
              .toList(),
        },
      );
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  @override
  Future<List<ScannedReceipt>> getReceipts({String? martId}) async {
    try {
      final response = await dio.get<Map<String, dynamic>>(
        '/receipts',
        queryParameters: {
          if (martId != null && martId.trim().isNotEmpty)
            'mart_id': martId.trim(),
        },
      );
      final data = response.data;
      if (data == null) {
        throw const ServerException(message: 'Empty response from server');
      }
      final receiptsRaw = data['receipts'] as List<dynamic>? ?? [];
      return receiptsRaw
          .map((e) => _parseReceipt(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  ScannedReceipt _parseReceipt(Map<String, dynamic> json) {
    final itemsRaw = json['items'] as List<dynamic>? ?? [];
    final items = itemsRaw.map((e) {
      final m = e as Map<String, dynamic>;
      return ReceiptLine(
        product: m['product'] as String? ?? '',
        price: m['price'] as String? ?? '',
        priceWithCurrency: m['price_with_currency'] as String? ?? '',
        needsReview: m['needs_review'] as bool? ?? false,
      );
    }).toList();

    final warningsRaw = json['warnings'] as List<dynamic>? ?? [];
    final warnings = warningsRaw.map((e) => '$e').toList();

    return ScannedReceipt(
      merchant: json['merchant'] as String? ?? '',
      date: json['date'] as String? ?? '',
      currency: json['currency'] as String? ?? '',
      items: items,
      subtotal: json['subtotal'] as String? ?? '',
      tax: json['tax'] as String? ?? '',
      warnings: warnings,
      rawText: json['raw_text'] as String? ?? '',
      imageUrl: json['image_url'] as String? ?? '',
      martId: json['mart_id'] as String? ?? '',
      martName: json['mart_name'] as String? ?? '',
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
          'Could not reach the API. Check RECEIPT_API_URL / your network (use host IP on a device).';
    }
    return ServerException(message: message, statusCode: status);
  }
}
