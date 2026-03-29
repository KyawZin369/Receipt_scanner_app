import 'package:dartz/dartz.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local/auth_local_datasource.dart';
import '../datasources/remote/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.remoteDatasource,
    required this.localDatasource,
    required this.networkInfo,
  });

  final AuthRemoteDatasource remoteDatasource;
  final AuthLocalDatasource localDatasource;
  final NetworkInfo networkInfo;

  @override
  AuthSession? get currentSession => localDatasource.currentSession;

  @override
  Future<Either<Failure, AuthSession>> login({
    required String email,
    required String password,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final session =
          await remoteDatasource.login(email: email, password: password);
      await localDatasource.saveSession(session);
      return Right(session);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, AuthSession>> register({
    required String username,
    required String email,
    required String password,
  }) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure());
    }
    try {
      final session = await remoteDatasource.register(
        username: username,
        email: email,
        password: password,
      );
      await localDatasource.saveSession(session);
      return Right(session);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    final t = localDatasource.currentSession?.accessToken;
    await localDatasource.clearSession();
    if (t != null && t.isNotEmpty) {
      if (!await networkInfo.isConnected) {
        return const Right(null);
      }
      try {
        await remoteDatasource.logout(accessToken: t);
      } on ServerException {
        return const Right(null);
      }
    }
    return const Right(null);
  }
}
