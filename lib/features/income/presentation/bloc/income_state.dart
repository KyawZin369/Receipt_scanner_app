part of 'income_bloc.dart';

sealed class IncomeState extends Equatable {
  const IncomeState();

  @override
  List<Object?> get props => [];
}

class IncomeInitial extends IncomeState {
  const IncomeInitial();
}

class IncomeLoading extends IncomeState {
  const IncomeLoading();
}

class IncomeLoaded extends IncomeState {
  const IncomeLoaded({required this.incomes, required this.summary});

  final List<Income> incomes;
  final IncomeSummary summary;

  @override
  List<Object?> get props => [incomes, summary];
}

class IncomeError extends IncomeState {
  const IncomeError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
