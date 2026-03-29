import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/mart.dart';
import '../../domain/repositories/mart_repository.dart';
import '../datasources/remote/mart_remote_datasource.dart';

class MartRepositoryImpl implements MartRepository {
  const MartRepositoryImpl({
    required this.remoteDatasource,
    required this.networkInfo,
  });

  final MartRemoteDatasource remoteDatasource;
  final NetworkInfo networkInfo;

  @override
  Future<Either<Failure, List<Mart>>> getMarts() async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final marts = await remoteDatasource.getMarts();
      return Right(marts);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Mart>> createMart({
    required String name,
    required String description,
    Uint8List? logoBytes,
    String? logoFilename,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final mart = await remoteDatasource.createMart(
        name: name,
        description: description,
        logoBytes: logoBytes,
        logoFilename: logoFilename,
      );
      return Right(mart);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }
}
