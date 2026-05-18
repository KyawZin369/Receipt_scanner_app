import 'package:dartz/dartz.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/income.dart';
import '../../domain/repositories/income_repository.dart';
import '../datasources/remote/income_remote_datasource.dart';

class IncomeRepositoryImpl implements IncomeRepository {
  const IncomeRepositoryImpl({
    required this.remoteDatasource,
    required this.networkInfo,
  });

  final IncomeRemoteDatasource remoteDatasource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, List<Income>>> getIncomes() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      return Right(await remoteDatasource.getIncomes());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, IncomeSummary>> getSummary() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      return Right(await remoteDatasource.getSummary());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Income>> addIncome({
    required String name,
    required String amount,
    required String recurrence,
    required String description,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final income = await remoteDatasource.addIncome(
        name: name,
        amount: amount,
        recurrence: recurrence,
        description: description,
      );
      return Right(income);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
