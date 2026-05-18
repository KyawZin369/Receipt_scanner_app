import 'package:dio/dio.dart';
import 'package:path/path.dart' as p;

import '../../../core/errors/exceptions.dart';
import '../../../core/text/receipt_ocr_text_analysis.dart';
import '../../../domain/entities/scan_image_input.dart';
import '../../../domain/entities/scanned_receipt.dart';

abstract class ReceiptScannerRemoteDatasource {
  Future<ScannedReceipt> scanReceipt(ScanImageInput image);

  Future<List<ScannedReceipt>> getReceipts({String? martId});

  Future<void> submitExpense(ScannedReceipt receipt);
}

class ReceiptScannerRemoteDatasourceImpl
    implements ReceiptScannerRemoteDatasource {
  ReceiptScannerRemoteDatasourceImpl({required this.dio});

  final Dio dio;

  @override
  Future<ScannedReceipt> scanReceipt(ScanImageInput image) async {
    final filename = p.basename(image.filename);
    FormData receiptFormData() => FormData.fromMap({
      'image': MultipartFile.fromBytes(
        image.bytes,
        filename: filename.isNotEmpty ? filename : 'receipt.jpg',
      ),
    });
    try {
      // Primary: server analyzes image with EasyOCR, then parses merchant / phone / products.
      final analyzeResponse = await dio.post<Map<String, dynamic>>(
        '/scan/receipt/analyze',
        data: receiptFormData(),
      );
      final analyzeData = analyzeResponse.data;
      if (analyzeData != null) {
        return await ReceiptOcrTextAnalysis.instance
            .refine(_parseReceipt(analyzeData));
      }
    } on DioException {
      // e.g. easyocr not installed — fall back to Tesseract receipt scan.
    }

    try {
      final receiptResponse = await dio.post<Map<String, dynamic>>(
        '/scan/receipt',
        data: receiptFormData(),
      );
      final receiptData = receiptResponse.data;
      if (receiptData != null) {
        return await ReceiptOcrTextAnalysis.instance
            .refine(_parseReceipt(receiptData));
      }
    } on DioException {
      // Fallbacks below.
    }

    try {
      final recognizedText = image.recognizedText.trim();
      if (recognizedText.isNotEmpty) {
        // Prefer structured parsing from client OCR text when image OCR endpoints fail.
        final receiptFromText = await dio.post<Map<String, dynamic>>(
          '/scan/receipt/client-text',
          data: {'filename': filename, 'text': recognizedText},
        );
        final parsedReceipt = receiptFromText.data;
        if (parsedReceipt != null) {
          return await ReceiptOcrTextAnalysis.instance
              .refine(_parseReceipt(parsedReceipt));
        }

        final response = await dio.post<Map<String, dynamic>>(
          '/scan/text/client',
          data: {'filename': filename, 'text': recognizedText},
        );
        final data = response.data;
        if (data == null) {
          throw const ServerException(message: 'Empty response from server');
        }
        final parsed = await _parseMinimalTextScan(data);
        if (parsed.rawText.trim().isNotEmpty || parsed.items.isNotEmpty) {
          return parsed;
        }
      }

      final formData = FormData.fromMap({
        'image': MultipartFile.fromBytes(
          image.bytes,
          filename: filename.isNotEmpty ? filename : 'receipt.jpg',
        ),
      });
      final fallbackResponse = await dio.post<Map<String, dynamic>>(
        '/scan/text',
        data: formData,
      );
      final fallbackData = fallbackResponse.data;
      if (fallbackData == null) {
        throw const ServerException(message: 'Empty response from server');
      }
      return await _parseMinimalTextScan({'text': fallbackData['text'] ?? ''});
    } on DioException catch (e) {
      throw _mapDio(e);
    }
  }

  Future<ScannedReceipt> _parseMinimalTextScan(Map<String, dynamic> json) async {
    final text = json['text'] as String? ?? '';
    final lines = text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final amountAtEnd = RegExp(
      r'^(?:\d+\s+)?(.+?)\s+(\d{1,3}(?:,\d{3})*(?:\.\d{1,2})?)$',
    );
    const skipWords = <String>[
      'total',
      'tax',
      'cashier',
      'counter',
      'slip',
      'phone',
      'paid',
      'change',
      'thank',
      'invoice',
      'date',
      'payment',
      'amount',
      'description',
      'open',
      'daily',
      'commercial',
    ];

    final items = <ReceiptLine>[];
    for (final line in lines) {
      final l = line.toLowerCase();
      if (skipWords.any(l.contains)) continue;
      final match = amountAtEnd.firstMatch(line);
      if (match == null) continue;
      final product = (match.group(1) ?? '').trim();
      final price = (match.group(2) ?? '').trim();
      if (product.length < 2 || price.isEmpty) continue;
      items.add(
        ReceiptLine(product: product, price: price, priceWithCurrency: price),
      );
    }

    final dateMatch = RegExp(
      r'\b\d{1,2}[/-]\d{1,2}[/-]\d{2,4}\b|\b\d{4}[/-]\d{1,2}[/-]\d{1,2}\b',
    ).firstMatch(text);

    final merchant = lines.firstWhere((line) {
      final low = line.toLowerCase();
      return line.length >= 3 &&
          line.length <= 60 &&
          RegExp(r'[A-Za-z]').hasMatch(line) &&
          !RegExp(r'\d{2,}').hasMatch(line) &&
          !skipWords.any(low.contains);
    }, orElse: () => 'Text Scan');

    final currency =
        RegExp(r'\b(Ks|MMK|KYAT)\b', caseSensitive: false).hasMatch(text)
        ? 'Ks'
        : '';

    final total = _formatAmount(_sumItemPrices(items));
    return ReceiptOcrTextAnalysis.instance.refine(
      ScannedReceipt(
        merchant: merchant,
        date: dateMatch?.group(0) ?? '',
        currency: currency,
        items: items,
        subtotal: '',
        tax: '',
        warnings: const [],
        rawText: text,
        totalAmount: items.isEmpty ? '' : total,
        imageUrl: '',
        martId: '',
        martName: '',
        phone: '',
      ),
    );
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
          if (receipt.martId.trim().isNotEmpty)
            'mart_id': receipt.martId.trim(),
          if (receipt.linkedIncomeId.trim().isNotEmpty)
            'linked_income_id': receipt.linkedIncomeId.trim(),
          if (receipt.linkedIncomeId.trim().isNotEmpty &&
              receipt.linkedIncomeAmount.trim().isNotEmpty)
            'linked_income_amount': receipt.linkedIncomeAmount.trim(),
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
    }).where((line) {
      final name = line.product.trim();
      final price = line.price.trim();
      if (name.isEmpty || price.isEmpty) return false;
      // Guard against backend OCR placeholders like "Line item 8".
      if (RegExp(r'^line\s+item\s+\d+$', caseSensitive: false).hasMatch(name)) {
        return false;
      }
      // Ignore obvious non-product header/noise rows.
      final low = name.toLowerCase();
      if (low == 'phone' || low == 'tel' || low == 'no' || low == 'no ;') {
        return false;
      }
      return true;
    }).toList();

    final warningsRaw = json['warnings'] as List<dynamic>? ?? [];
    final warnings = warningsRaw.map((e) => '$e').toList();
    final totalFromApi = (json['total_amount'] as String? ?? '').trim();
    final totalAmount = totalFromApi.isNotEmpty
        ? totalFromApi
        : _formatAmount(_sumItemPrices(items));

    return ScannedReceipt(
      merchant: json['merchant'] as String? ?? '',
      date: json['date'] as String? ?? '',
      currency: json['currency'] as String? ?? '',
      items: items,
      subtotal: json['subtotal'] as String? ?? '',
      tax: json['tax'] as String? ?? '',
      warnings: warnings,
      rawText: json['raw_text'] as String? ?? '',
      totalAmount: totalAmount,
      imageUrl: json['image_url'] as String? ?? '',
      martId: json['mart_id'] as String? ?? '',
      martName: json['mart_name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      linkedIncomeId: json['linked_income_id'] as String? ?? '',
      linkedIncomeAmount: json['linked_income_amount'] as String? ?? '',
    );
  }

  double _sumItemPrices(List<ReceiptLine> items) {
    var total = 0.0;
    for (final line in items) {
      final value = _parsePrice(line.price);
      total += value;
    }
    return total;
  }

  String _formatAmount(double amount) {
    if ((amount - amount.roundToDouble()).abs() < 0.0000001) {
      return amount.round().toString();
    }
    return amount.toStringAsFixed(2);
  }

  double _parsePrice(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9.]'), '');
    if (cleaned.isEmpty) return 0.0;
    final firstDot = cleaned.indexOf('.');
    final normalized = firstDot == -1
        ? cleaned
        : cleaned.substring(0, firstDot + 1) +
              cleaned.substring(firstDot + 1).replaceAll('.', '');
    return double.tryParse(normalized) ?? 0.0;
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
