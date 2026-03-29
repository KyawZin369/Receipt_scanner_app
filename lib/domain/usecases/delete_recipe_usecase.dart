import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../repositories/recipe_repository.dart';
import 'base_usecase.dart';

class DeleteRecipeUseCase extends UseCase<void, String> {
  final RecipeRepository _repository;
  DeleteRecipeUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call(String id) =>
      _repository.deleteRecipe(id);
}
