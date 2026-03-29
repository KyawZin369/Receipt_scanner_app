import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/recipe.dart';
import '../../../../domain/usecases/get_saved_recipes_usecase.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetSavedRecipesUseCase getSavedRecipes;

  HomeBloc({required this.getSavedRecipes}) : super(const HomeInitial()) {
    on<HomeLoadRecipesEvent>(_onLoad);
    on<HomeRefreshEvent>(_onRefresh);
  }

  Future<void> _onLoad(
    HomeLoadRecipesEvent event,
    Emitter<HomeState> emit,
  ) async {
    emit(const HomeLoading());
    final result = await getSavedRecipes();
    result.fold(
      (failure) => emit(HomeError(failure.message)),
      (recipes) => emit(HomeLoaded(savedRecipes: recipes)),
    );
  }

  Future<void> _onRefresh(
    HomeRefreshEvent event,
    Emitter<HomeState> emit,
  ) async {
    final result = await getSavedRecipes();
    result.fold(
      (failure) => emit(HomeError(failure.message)),
      (recipes) => emit(HomeLoaded(savedRecipes: recipes)),
    );
  }
}
