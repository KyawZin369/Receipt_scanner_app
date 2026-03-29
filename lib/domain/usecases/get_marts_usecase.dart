import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/mart.dart';
import '../repositories/mart_repository.dart';
import 'base_usecase.dart';

class GetMartsUseCase extends NoParamsUseCase<List<Mart>> {
  GetMartsUseCase(this._repository);

  final MartRepository _repository;

  @override
  Future<Either<Failure, List<Mart>>> call() => _repository.getMarts();
}
