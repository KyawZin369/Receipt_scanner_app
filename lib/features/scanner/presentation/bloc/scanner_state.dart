part of 'scanner_bloc.dart';

abstract class ScannerState extends Equatable {
  const ScannerState();

  @override
  List<Object?> get props => [];
}

class ScannerIdle extends ScannerState {
  const ScannerIdle();
}

class ScannerScanning extends ScannerState {
  const ScannerScanning();
}

class ScannerSuccess extends ScannerState {
  final ScannedReceipt receipt;
  const ScannerSuccess(this.receipt);

  @override
  List<Object?> get props => [receipt];
}

class ScannerSaved extends ScannerState {
  final ScannedReceipt receipt;
  const ScannerSaved(this.receipt);

  @override
  List<Object?> get props => [receipt];
}

class ScannerError extends ScannerState {
  final String message;
  const ScannerError(this.message);

  @override
  List<Object?> get props => [message];
}
