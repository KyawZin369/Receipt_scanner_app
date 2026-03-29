import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/recipe.dart';
import '../repositories/recipe_repository.dart';
import 'base_usecase.dart';

class SaveRecipeUseCase extends UseCase<void, Recipe> {
  final RecipeRepository _repository;
  SaveRecipeUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call(Recipe params) =>
      _repository.saveRecipe(params);
}
