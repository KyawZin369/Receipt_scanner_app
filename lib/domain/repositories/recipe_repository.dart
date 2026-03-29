import 'package:dartz/dartz.dart';

import '../entities/recipe.dart';
import '../../core/errors/failures.dart';

abstract class RecipeRepository {
  /// Fetch recipes from remote matching [query]. Falls back to cache.
  Future<Either<Failure, List<Recipe>>> searchRecipes(String query);

  /// Load all locally saved recipes from Hive.
  Future<Either<Failure, List<Recipe>>> getSavedRecipes();

  /// Persist a recipe to Hive.
  Future<Either<Failure, void>> saveRecipe(Recipe recipe);

  /// Remove a recipe from Hive by [id].
  Future<Either<Failure, void>> deleteRecipe(String id);

  /// Parse a scanned [rawValue] (barcode, QR, OCR text) into a [Recipe].
  Future<Either<Failure, Recipe>> scanRecipe(String rawValue);
}
