import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/mock/mock_recipes.dart';
import '../../core/network/network_info.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/repositories/recipe_repository.dart';
import '../datasources/local/recipe_local_datasource.dart';
import '../datasources/remote/recipe_remote_datasource.dart';

class RecipeRepositoryImpl implements RecipeRepository {
  final RecipeLocalDatasource localDatasource;
  final RecipeRemoteDatasource remoteDatasource;
  final NetworkInfo networkInfo;

  const RecipeRepositoryImpl({
    required this.localDatasource,
    required this.remoteDatasource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Recipe>>> getSavedRecipes() async {
    try {
      return Right(localDatasource.getSavedRecipes());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<Recipe>>> searchRecipes(String query) async {
    // Return filtered mock data while backend is not connected.
    final results = MockRecipes.all
        .where((r) =>
            r.name.toLowerCase().contains(query.toLowerCase()) ||
            (r.category?.toLowerCase().contains(query.toLowerCase()) ?? false))
        .toList();
    return Right(results);
  }

  @override
  Future<Either<Failure, void>> saveRecipe(Recipe recipe) async {
    try {
      await localDatasource.saveRecipe(recipe);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteRecipe(String id) async {
    try {
      await localDatasource.deleteRecipe(id);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, Recipe>> scanRecipe(String rawValue) async {
    try {
      return Right(_parseRawScan(rawValue));
    } catch (e) {
      return Left(ScanFailure('Could not parse scan: $e'));
    }
  }

  Recipe _parseRawScan(String raw) {
    final scanType = raw.startsWith('http')
        ? RecipeScanType.qrCode
        : raw.length < 20
            ? RecipeScanType.barcode
            : RecipeScanType.ocr;

    return Recipe(
      id: const Uuid().v4(),
      name: 'Scanned Recipe',
      description: raw.length > 200 ? raw.substring(0, 200) : raw,
      ingredients: const [],
      instructions: [raw],
      createdAt: DateTime.now(),
      scanType: scanType,
    );
  }
}
