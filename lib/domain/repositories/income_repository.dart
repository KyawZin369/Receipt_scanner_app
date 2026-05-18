import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/income.dart';

abstract class IncomeRepository {
  Future<Either<Failure, List<Income>>> getIncomes();

  Future<Either<Failure, IncomeSummary>> getSummary();

  Future<Either<Failure, Income>> addIncome({
    required String name,
    required String amount,
    required String recurrence,
    required String description,
  });
}
