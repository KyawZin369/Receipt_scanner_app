import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/income.dart';
import '../repositories/income_repository.dart';
import 'base_usecase.dart';

class GetIncomeSummaryUseCase extends NoParamsUseCase<IncomeSummary> {
  GetIncomeSummaryUseCase(this._repository);

  final IncomeRepository _repository;

  @override
  Future<Either<Failure, IncomeSummary>> call() => _repository.getSummary();
}
