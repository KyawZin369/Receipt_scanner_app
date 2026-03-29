import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../models/recipe_model.dart';

abstract class RecipeRemoteDatasource {
  Future<List<RecipeModel>> searchRecipes(String query, {int offset = 0});
  Future<RecipeModel> getRecipeById(int id);
  Future<RecipeModel?> getRecipeByBarcode(String barcode);
}

class RecipeRemoteDatasourceImpl implements RecipeRemoteDatasource {
  final Dio dio;

  RecipeRemoteDatasourceImpl({required this.dio});

  @override
  Future<List<RecipeModel>> searchRecipes(
    String query, {
    int offset = 0,
  }) async {
    try {
      final response = await dio.get(
        ApiConstants.searchRecipes,
        queryParameters: {
          ApiConstants.queryParam: query,
          ApiConstants.numberParam: 20,
          ApiConstants.offsetParam: offset,
          'addRecipeInformation': true,
        },
      );
      final results = response.data['results'] as List<dynamic>;
      return results
          .map((e) => RecipeModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(
        message: e.message ?? 'Server error',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<RecipeModel> getRecipeById(int id) async {
    try {
      final response = await dio.get(
        ApiConstants.recipeInfo.replaceAll('{id}', '$id'),
        queryParameters: {'includeNutrition': false},
      );
      return RecipeModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerException(
        message: e.message ?? 'Failed to fetch recipe',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<RecipeModel?> getRecipeByBarcode(String barcode) async {
    // Implement barcode → ingredient lookup here.
    // E.g. use Open Food Facts API or similar.
    return null;
  }
}
