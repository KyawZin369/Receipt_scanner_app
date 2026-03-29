import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/recipe.dart';
import '../../../../domain/usecases/delete_recipe_usecase.dart';
import '../../../../domain/usecases/save_recipe_usecase.dart';

part 'recipe_detail_event.dart';
part 'recipe_detail_state.dart';

class RecipeDetailBloc extends Bloc<RecipeDetailEvent, RecipeDetailState> {
  final SaveRecipeUseCase saveRecipe;
  final DeleteRecipeUseCase deleteRecipe;

  RecipeDetailBloc({
    required this.saveRecipe,
    required this.deleteRecipe,
  }) : super(const RecipeDetailInitial()) {
    on<RecipeDetailLoadEvent>(_onLoad);
    on<RecipeDetailToggleSaveEvent>(_onToggleSave);
  }

  void _onLoad(RecipeDetailLoadEvent event, Emitter<RecipeDetailState> emit) {
    emit(RecipeDetailLoaded(recipe: event.recipe));
  }

  Future<void> _onToggleSave(
    RecipeDetailToggleSaveEvent event,
    Emitter<RecipeDetailState> emit,
  ) async {
    final current = state;
    if (current is! RecipeDetailLoaded) return;

    emit(current.copyWith(isSaving: true));

    if (current.recipe.isSaved) {
      final result = await deleteRecipe(current.recipe.id);
      result.fold(
        (failure) => emit(RecipeDetailError(failure.message)),
        (_) => emit(RecipeDetailLoaded(
            recipe: current.recipe.copyWith(isSaved: false))),
      );
    } else {
      final result = await saveRecipe(current.recipe);
      result.fold(
        (failure) => emit(RecipeDetailError(failure.message)),
        (_) => emit(RecipeDetailLoaded(
            recipe: current.recipe.copyWith(isSaved: true))),
      );
    }
  }
}
