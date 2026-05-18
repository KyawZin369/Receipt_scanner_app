part of 'scanner_bloc.dart';

abstract class ScannerEvent extends Equatable {
  const ScannerEvent();

  @override
  List<Object?> get props => [];
}

/// User picked or captured a receipt image; uploaded to `POST /scan/receipt`.
class ScannerImagePickedEvent extends ScannerEvent {
  final ScanImageInput image;
  const ScannerImagePickedEvent(this.image);

  @override
  List<Object?> get props => [image];
}

/// Persist scanned receipt via `POST /expenses` on the Python API.
class ScannerSaveExpenseEvent extends ScannerEvent {
  final ScannedReceipt receipt;
  const ScannerSaveExpenseEvent(this.receipt);

  @override
  List<Object?> get props => [receipt];
}

class ScannerResetEvent extends ScannerEvent {
  const ScannerResetEvent();
}
