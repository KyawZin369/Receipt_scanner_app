part of 'recipe_detail_bloc.dart';

abstract class RecipeDetailEvent extends Equatable {
  const RecipeDetailEvent();

  @override
  List<Object?> get props => [];
}

class RecipeDetailLoadEvent extends RecipeDetailEvent {
  final Recipe recipe;
  const RecipeDetailLoadEvent(this.recipe);

  @override
  List<Object?> get props => [recipe];
}

class RecipeDetailToggleSaveEvent extends RecipeDetailEvent {
  const RecipeDetailToggleSaveEvent();
}
