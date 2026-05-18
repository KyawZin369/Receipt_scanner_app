import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../core/errors/failures.dart';
import '../entities/income.dart';
import '../repositories/income_repository.dart';
import 'base_usecase.dart';

class AddIncomeParams extends Equatable {
  const AddIncomeParams({
    required this.name,
    required this.amount,
    required this.recurrence,
    required this.description,
  });

  final String name;
  final String amount;
  final String recurrence;
  final String description;

  @override
  List<Object?> get props => [name, amount, recurrence, description];
}

class AddIncomeUseCase extends UseCase<Income, AddIncomeParams> {
  AddIncomeUseCase(this._repository);

  final IncomeRepository _repository;

  @override
  Future<Either<Failure, Income>> call(AddIncomeParams params) {
    return _repository.addIncome(
      name: params.name,
      amount: params.amount,
      recurrence: params.recurrence,
      description: params.description,
    );
  }
}
