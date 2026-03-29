import 'package:freezed_annotation/freezed_annotation.dart';

import 'ingredient.dart';

part 'recipe.freezed.dart';

enum RecipeScanType { barcode, qrCode, ocr, manual }

@freezed
class Recipe with _$Recipe {
  const factory Recipe({
    required String id,
    required String name,
    required String description,
    required List<Ingredient> ingredients,
    required List<String> instructions,
    required DateTime createdAt,
    String? imageUrl,
    String? sourceUrl,
    String? category,
    int? prepTimeMinutes,
    int? cookTimeMinutes,
    int? servings,
    double? rating,
    @Default(false) bool isSaved,
    @Default(RecipeScanType.manual) RecipeScanType scanType,
  }) = _Recipe;
}
