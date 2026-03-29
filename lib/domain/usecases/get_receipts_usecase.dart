import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../core/errors/failures.dart';
import '../entities/scanned_receipt.dart';
import '../repositories/receipt_scanner_repository.dart';
import 'base_usecase.dart';

class GetReceiptsParams extends Equatable {
  const GetReceiptsParams({this.martId});

  /// When set, only receipts for this mart (`GET /receipts?mart_id=`).
  final String? martId;

  @override
  List<Object?> get props => [martId];
}

class GetReceiptsUseCase extends UseCase<List<ScannedReceipt>, GetReceiptsParams> {
  GetReceiptsUseCase(this._repository);

  final ReceiptScannerRepository _repository;

  @override
  Future<Either<Failure, List<ScannedReceipt>>> call(GetReceiptsParams params) =>
      _repository.getReceipts(martId: params.martId);
}
