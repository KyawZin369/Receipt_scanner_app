import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/income.dart';
import '../../../../domain/usecases/get_income_summary_usecase.dart';
import '../../../../domain/usecases/get_incomes_usecase.dart';

part 'income_event.dart';
part 'income_state.dart';

class IncomeBloc extends Bloc<IncomeEvent, IncomeState> {
  IncomeBloc({required this.getIncomes, required this.getSummary})
    : super(const IncomeInitial()) {
    on<IncomeLoadEvent>(_onLoad);
  }

  final GetIncomesUseCase getIncomes;
  final GetIncomeSummaryUseCase getSummary;

  Future<void> _onLoad(IncomeLoadEvent event, Emitter<IncomeState> emit) async {
    emit(const IncomeLoading());
    final summaryResult = await getSummary();
    await summaryResult.fold(
      (failure) async => emit(IncomeError(failure.message)),
      (summary) async {
        final incomesResult = await getIncomes();
        incomesResult.fold(
          (failure) => emit(IncomeError(failure.message)),
          (incomes) => emit(IncomeLoaded(incomes: incomes, summary: summary)),
        );
      },
    );
  }
}
