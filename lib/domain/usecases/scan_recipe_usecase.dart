import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/recipe.dart';
import '../repositories/recipe_repository.dart';
import 'base_usecase.dart';

class ScanRecipeUseCase extends UseCase<Recipe, String> {
  final RecipeRepository _repository;
  ScanRecipeUseCase(this._repository);

  @override
  Future<Either<Failure, Recipe>> call(String rawValue) =>
      _repository.scanRecipe(rawValue);
}
