import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/auth_session.dart';

abstract class AuthRepository {
  AuthSession? get currentSession;

  Future<Either<Failure, AuthSession>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, AuthSession>> register({
    required String username,
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> logout();
}
