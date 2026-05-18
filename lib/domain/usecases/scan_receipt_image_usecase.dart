import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/scan_image_input.dart';
import '../entities/scanned_receipt.dart';
import '../repositories/receipt_scanner_repository.dart';
import 'base_usecase.dart';

class ScanReceiptImageUseCase extends UseCase<ScannedReceipt, ScanImageInput> {
  ScanReceiptImageUseCase(this._repository);

  final ReceiptScannerRepository _repository;

  @override
  Future<Either<Failure, ScannedReceipt>> call(ScanImageInput image) =>
      _repository.scanReceiptImage(image);
}
