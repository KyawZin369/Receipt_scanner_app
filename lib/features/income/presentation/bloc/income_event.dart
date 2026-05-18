part of 'income_bloc.dart';

sealed class IncomeEvent extends Equatable {
  const IncomeEvent();

  @override
  List<Object?> get props => [];
}

class IncomeLoadEvent extends IncomeEvent {
  const IncomeLoadEvent();
}
