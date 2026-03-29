part of 'home_bloc.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class HomeLoadRecipesEvent extends HomeEvent {
  const HomeLoadRecipesEvent();
}

class HomeSearchRecipesEvent extends HomeEvent {
  final String query;
  const HomeSearchRecipesEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class HomeRefreshEvent extends HomeEvent {
  const HomeRefreshEvent();
}
