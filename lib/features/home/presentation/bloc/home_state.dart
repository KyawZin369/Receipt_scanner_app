part of 'home_bloc.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {
  const HomeInitial();
}

class HomeLoading extends HomeState {
  const HomeLoading();
}

class HomeLoaded extends HomeState {
  final List<Recipe> savedRecipes;
  final String searchQuery;

  const HomeLoaded({
    required this.savedRecipes,
    this.searchQuery = '',
  });

  HomeLoaded copyWith({
    List<Recipe>? savedRecipes,
    String? searchQuery,
  }) =>
      HomeLoaded(
        savedRecipes: savedRecipes ?? this.savedRecipes,
        searchQuery: searchQuery ?? this.searchQuery,
      );

  @override
  List<Object?> get props => [savedRecipes, searchQuery];
}

class HomeError extends HomeState {
  final String message;
  const HomeError(this.message);

  @override
  List<Object?> get props => [message];
}
