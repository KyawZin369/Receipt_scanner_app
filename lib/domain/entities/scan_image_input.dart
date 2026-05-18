import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class ScanImageInput extends Equatable {
  const ScanImageInput({
    required this.bytes,
    required this.filename,
    this.recognizedText = '',
  });

  final Uint8List bytes;
  final String filename;
  final String recognizedText;

  @override
  List<Object?> get props => [bytes.length, filename, recognizedText];
}
