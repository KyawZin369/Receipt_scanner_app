import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/scan_image_input.dart';
import '../entities/scanned_receipt.dart';

abstract class ReceiptScannerRepository {
  Future<Either<Failure, ScannedReceipt>> scanReceiptImage(ScanImageInput image);
  Future<Either<Failure, List<ScannedReceipt>>> getReceipts({String? martId});

  Future<Either<Failure, Unit>> submitExpense(ScannedReceipt receipt);
}
