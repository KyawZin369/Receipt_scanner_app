import 'package:equatable/equatable.dart';

class ReceiptLine extends Equatable {
  const ReceiptLine({
    required this.product,
    required this.price,
    this.priceWithCurrency = '',
    this.needsReview = false,
  });

  final String product;
  final String price;
  final String priceWithCurrency;
  final bool needsReview;

  @override
  List<Object?> get props =>
      [product, price, priceWithCurrency, needsReview];
}

class ScannedReceipt extends Equatable {
  const ScannedReceipt({
    required this.merchant,
    required this.date,
    required this.currency,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.warnings,
    required this.rawText,
    this.imageUrl = '',
    this.martId = '',
    this.martName = '',
  });

  final String merchant;
  final String date;
  final String currency;
  final List<ReceiptLine> items;
  final String subtotal;
  final String tax;
  final List<String> warnings;
  final String rawText;
  final String imageUrl;
  /// Optional link to a mart (`marts.id`); one mart has many receipts.
  final String martId;
  /// Denormalized store name for list UI.
  final String martName;

  /// Display title when merchant is empty.
  String get displayTitle =>
      merchant.trim().isNotEmpty ? merchant.trim() : 'Receipt';

  ScannedReceipt copyWith({
    String? merchant,
    String? date,
    String? currency,
    List<ReceiptLine>? items,
    String? subtotal,
    String? tax,
    List<String>? warnings,
    String? rawText,
    String? imageUrl,
    String? martId,
    String? martName,
  }) {
    return ScannedReceipt(
      merchant: merchant ?? this.merchant,
      date: date ?? this.date,
      currency: currency ?? this.currency,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      warnings: warnings ?? this.warnings,
      rawText: rawText ?? this.rawText,
      imageUrl: imageUrl ?? this.imageUrl,
      martId: martId ?? this.martId,
      martName: martName ?? this.martName,
    );
  }

  @override
  List<Object?> get props => [
        merchant,
        date,
        currency,
        items,
        subtotal,
        tax,
        warnings,
        rawText,
        imageUrl,
        martId,
        martName,
      ];
}
