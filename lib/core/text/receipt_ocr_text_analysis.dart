import 'package:flutter/services.dart' show rootBundle;
import 'package:text_analysis/extensions.dart';

import '../../domain/entities/scanned_receipt.dart';

/// Receipt-focused normalization using [text_analysis] string metrics (edit
/// distance) plus a ~10k common-English word list for spelling correction.
///
/// Filters non-product rows (opening hours, slip metadata, tax labels) and
/// recomputes [ScannedReceipt.totalAmount] from remaining line items only.
class ReceiptOcrTextAnalysis {
  ReceiptOcrTextAnalysis._();

  static final ReceiptOcrTextAnalysis instance = ReceiptOcrTextAnalysis._();

  Set<String>? _dict;
  Map<int, List<String>>? _wordsByLength;
  Future<void>? _loading;

  /// Extra tokens common on Myanmar POS / FMCG receipts (not all in 10k list).
  static const Set<String> _receiptLexicon = {
    'city',
    'express',
    'coca',
    'cola',
    'zero',
    'commercial',
    'tax',
    'taxpayer',
    'kyat',
    'counter',
    'cashier',
    'slip',
    'daily',
    'open',
    'menthol',
    'shampoo',
    'toothpaste',
    'receipt',
    'total',
    'inclusive',
    'qty',
    'amount',
  };

  static final RegExp _noiseLine = RegExp(
    r'(opsen\s*dally|open\s*daily|open\s*dally|'
    r'slip\s*(ho|no)|slip\s*no\.|'
    r'comerclal|commercial\s*tax|'
    r'^[\s\(]*iity\s+hxpress|^\(?iity)',
    caseSensitive: false,
  );
  static final RegExp _taxLine = RegExp(
    r'\b(tax|vat|gst|commercial\s*tax|comercial\s*tax|ct\()',
    caseSensitive: false,
  );

  static final RegExp _skuToken = RegExp(
    r'^(SU\d|[\d,]{2,}|[\d]+(?:ML|ml|G|g|KG|kg)\b|[\d,.]+$)',
    caseSensitive: false,
  );

  Future<void> ensureLoaded() {
    _loading ??= _loadDictionary();
    return _loading!;
  }

  Future<void> _loadDictionary() async {
    if (_dict != null) return;
    final raw = await rootBundle.loadString(
      'assets/dictionaries/google_10000_english.txt',
    );
    final words = raw
        .split(RegExp(r'\s+|\n'))
        .map((w) => w.trim().toLowerCase())
        .where((w) => w.length >= 2 && RegExp(r'^[a-z]+$').hasMatch(w))
        .toSet()
      ..addAll(_receiptLexicon);

    _dict = words;
    final byLen = <int, List<String>>{};
    for (final w in words) {
      byLen.putIfAbsent(w.length, () => []).add(w);
    }
    _wordsByLength = byLen;
  }

  /// Whether this parsed “product” line is receipt metadata, not an SKU.
  bool isNoiseProductLine(String product) {
    final p = product.trim();
    if (p.isEmpty) return true;
    final low = p.toLowerCase();
    return _noiseLine.hasMatch(low) || _taxLine.hasMatch(low);
  }

  /// Normalize store name (City Express OCR variants).
  String normalizeMerchant(String raw) {
    var s = raw.trim();
    if (s.isEmpty) return s;
    s = s.replaceAll(RegExp(r'^[(\[\{]+'), '').replaceAll(RegExp(r'[)\]\}]+$'), '');
    s = s.replaceAll(';', 'i').replaceAll('|', 'l');
    final low = s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\s]'), ' ');
    final compact = low.replaceAll(RegExp(r'\s+'), ' ');
    if (RegExp(r'(iity|city|c.?ty).*(hxpress|express|xpress)', caseSensitive: false)
        .hasMatch(compact)) {
      return 'City Express';
    }
    if (compact.contains('express') && compact.contains('city')) {
      return 'City Express';
    }
    return _correctEnglishPhraseSync(s);
  }

  /// Correct [raw] using the loaded dictionary (call after [ensureLoaded]).
  String correctProductLabel(String raw) => _correctEnglishPhraseSync(raw);

  String _correctEnglishPhraseSync(String raw) {
    final dict = _dict;
    final byLen = _wordsByLength;
    if (dict == null || byLen == null) return raw;

    final out = StringBuffer();
    final tokens = raw.split(RegExp(r'\s+'));
    for (var i = 0; i < tokens.length; i++) {
      if (i > 0) out.write(' ');
      final t = tokens[i];
      final stripped = t.replaceAll(RegExp(r'^[^\w]+|[^\w]+$'), '');
      if (stripped.isEmpty) {
        out.write(t);
        continue;
      }
      if (_skuToken.hasMatch(stripped) ||
          RegExp(r'^\d').hasMatch(stripped) && stripped.contains(RegExp(r'[a-z]', caseSensitive: false))) {
        out.write(t);
        continue;
      }
      final lower = stripped.toLowerCase();
      if (dict.contains(lower)) {
        out.write(_matchCase(stripped, lower));
        continue;
      }
      final best = _bestDictionaryMatch(lower, dict, byLen);
      if (best != null && best != lower) {
        out.write(_matchCase(stripped, best));
      } else {
        out.write(t);
      }
    }
    return out.toString().trim();
  }

  String _matchCase(String original, String canonicalLower) {
    if (original == original.toUpperCase()) return canonicalLower.toUpperCase();
    if (original.isNotEmpty &&
        original[0] == original[0].toUpperCase() &&
        original.substring(1) == original.substring(1).toLowerCase()) {
      if (canonicalLower.isEmpty) return canonicalLower;
      return canonicalLower[0].toUpperCase() + canonicalLower.substring(1);
    }
    return canonicalLower;
  }

  String? _bestDictionaryMatch(
    String word,
    Set<String> dict,
    Map<int, List<String>> byLen,
  ) {
    if (word.length < 3) return dict.contains(word) ? word : null;
    const maxDist = 2;
    final lo = word.length - 2;
    final hi = word.length + 2;
    var bestWord = '';
    var bestDist = maxDist + 1;
    for (var len = lo; len <= hi; len++) {
      if (len < 2) continue;
      final bucket = byLen[len];
      if (bucket == null) continue;
      for (final cand in bucket) {
        if ((cand[0] != word[0]) && (word.length >= 5)) {
          continue;
        }
        final d = word.editDistance(cand);
        if (d < bestDist || (d == bestDist && cand.length < bestWord.length)) {
          bestDist = d;
          bestWord = cand;
          if (bestDist == 0) return cand;
        }
      }
    }
    if (bestDist <= maxDist && bestWord.isNotEmpty) return bestWord;
    return null;
  }

  double _parseAmount(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^0-9.]'), '');
    if (cleaned.isEmpty) return 0;
    final firstDot = cleaned.indexOf('.');
    final normalized = firstDot == -1
        ? cleaned
        : cleaned.substring(0, firstDot + 1) +
            cleaned.substring(firstDot + 1).replaceAll('.', '');
    return double.tryParse(normalized) ?? 0;
  }

  String _formatTotal(double amount) {
    if ((amount - amount.roundToDouble()).abs() < 1e-9) {
      return amount.round().toString();
    }
    return amount.toStringAsFixed(2);
  }

  double _sumItems(List<ReceiptLine> items) {
    var t = 0.0;
    for (final line in items) {
      t += _parseAmount(line.price);
    }
    return t;
  }

  /// Merge OCR-wrapped rows (e.g. TEETH 150G / PORT MENTHOL on next line) so
  /// bogus middle prices are not summed into [totalAmount].
  List<ReceiptLine> mergeWrappedLineItems(List<ReceiptLine> lines) {
    if (lines.length < 2) return lines;
    final out = <ReceiptLine>[lines.first];
    for (var i = 1; i < lines.length; i++) {
      final prev = out.last;
      final cur = lines[i];
      if (_shouldMergeWrappedProductRow(prev, cur)) {
        out[out.length - 1] = ReceiptLine(
          product: '${prev.product} ${cur.product}'.trim(),
          price: prev.price,
          priceWithCurrency: prev.priceWithCurrency,
          needsReview: prev.needsReview,
        );
      } else {
        out.add(cur);
      }
    }
    return out;
  }

  bool _shouldMergeWrappedProductRow(ReceiptLine prev, ReceiptLine cur) {
    final pl = prev.product.toLowerCase();
    final cl = cur.product.toLowerCase();
    final cp = _parseAmount(cur.price);

    if (pl.contains('toothpaste') ||
        pl.contains('laser') ||
        pl.contains('l_aser') ||
        pl.contains('whit')) {
      if (cl.contains('teeth') && cp > 0 && cp < 8000) return true;
      if (RegExp(r'^e\s+teeth\b').hasMatch(cl) && cp < 8000) return true;
    }
    if (pl.contains('shampoo')) {
      if ((cl.contains('menthol') || cl.contains('port')) && cp > 0 && cp < 20000) {
        return true;
      }
    }
    return false;
  }

  /// Drop noise rows, spell-correct labels, fix merchant, recompute total.
  Future<ScannedReceipt> refine(ScannedReceipt receipt) async {
    await ensureLoaded();

    final noiseFiltered = receipt.items.where((line) {
      return !isNoiseProductLine(line.product);
    }).toList();

    var mergedLines = mergeWrappedLineItems(noiseFiltered);
    if (mergedLines.length > 20) {
      // Very long OCR outputs often include footer/meta rows; keep strict items.
      mergedLines = mergedLines.where((line) {
        final p = line.product.toLowerCase();
        return !p.contains('total') &&
            !p.contains('inclusive') &&
            !p.contains('paid by') &&
            !p.contains('slip');
      }).toList();
    }

    final kept = <ReceiptLine>[];
    for (final line in mergedLines) {
      final fixed = correctProductLabel(line.product);
      final pwc = receipt.currency.trim().isNotEmpty
          ? '${line.price} ${receipt.currency}'.trim()
          : line.price;
      kept.add(
        ReceiptLine(
          product: fixed,
          price: line.price,
          priceWithCurrency: pwc,
          needsReview: line.needsReview,
        ),
      );
    }

    final merchant = normalizeMerchant(receipt.merchant);
    final total = _formatTotal(_sumItems(kept));

    return receipt.copyWith(
      merchant: merchant,
      items: kept,
      totalAmount: kept.isEmpty ? '' : total,
      tax: '',
      subtotal: '',
    );
  }
}
