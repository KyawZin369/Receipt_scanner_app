part of 'recipe_detail_bloc.dart';

abstract class RecipeDetailState extends Equatable {
  const RecipeDetailState();

  @override
  List<Object?> get props => [];
}

class RecipeDetailInitial extends RecipeDetailState {
  const RecipeDetailInitial();
}

class RecipeDetailLoaded extends RecipeDetailState {
  final Recipe recipe;
  final bool isSaving;

  const RecipeDetailLoaded({required this.recipe, this.isSaving = false});

  RecipeDetailLoaded copyWith({Recipe? recipe, bool? isSaving}) =>
      RecipeDetailLoaded(
        recipe: recipe ?? this.recipe,
        isSaving: isSaving ?? this.isSaving,
      );

  @override
  List<Object?> get props => [recipe, isSaving];
}

class RecipeDetailError extends RecipeDetailState {
  final String message;
  const RecipeDetailError(this.message);

  @override
  List<Object?> get props => [message];
}
