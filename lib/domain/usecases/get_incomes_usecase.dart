import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/income.dart';
import '../repositories/income_repository.dart';
import 'base_usecase.dart';

class GetIncomesUseCase extends NoParamsUseCase<List<Income>> {
  GetIncomesUseCase(this._repository);

  final IncomeRepository _repository;

  @override
  Future<Either<Failure, List<Income>>> call() => _repository.getIncomes();
}
