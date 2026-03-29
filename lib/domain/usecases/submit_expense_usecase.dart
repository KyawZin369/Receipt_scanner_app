import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/scanned_receipt.dart';
import '../repositories/receipt_scanner_repository.dart';
import 'base_usecase.dart';

class SubmitExpenseUseCase extends UseCase<Unit, ScannedReceipt> {
  SubmitExpenseUseCase(this._repository);

  final ReceiptScannerRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(ScannedReceipt receipt) =>
      _repository.submitExpense(receipt);
}
