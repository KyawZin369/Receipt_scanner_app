import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/recipe.dart';
import '../repositories/recipe_repository.dart';
import 'base_usecase.dart';

class GetSavedRecipesUseCase extends NoParamsUseCase<List<Recipe>> {
  final RecipeRepository _repository;
  GetSavedRecipesUseCase(this._repository);

  @override
  Future<Either<Failure, List<Recipe>>> call() =>
      _repository.getSavedRecipes();
}
