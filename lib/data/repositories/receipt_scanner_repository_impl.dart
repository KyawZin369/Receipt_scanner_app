import 'package:dartz/dartz.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/scan_image_input.dart';
import '../../domain/entities/scanned_receipt.dart';
import '../../domain/repositories/receipt_scanner_repository.dart';
import '../datasources/remote/receipt_scanner_remote_datasource.dart';

class ReceiptScannerRepositoryImpl implements ReceiptScannerRepository {
  const ReceiptScannerRepositoryImpl({
    required this.remoteDatasource,
    required this.networkInfo,
  });

  final ReceiptScannerRemoteDatasource remoteDatasource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, ScannedReceipt>> scanReceiptImage(
      ScanImageInput image) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final receipt = await remoteDatasource.scanReceipt(image);
      return Right(receipt);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<ScannedReceipt>>> getReceipts({String? martId}) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final receipts = await remoteDatasource.getReceipts(martId: martId);
      return Right(receipts);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Unit>> submitExpense(ScannedReceipt receipt) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      await remoteDatasource.submitExpense(receipt);
      return const Right(unit);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
