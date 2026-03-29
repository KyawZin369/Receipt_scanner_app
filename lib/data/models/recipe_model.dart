import '../../domain/entities/recipe.dart';
import 'ingredient_model.dart';

/// JSON-only data model — Hive storage retired; recipe data lives in backend.
class RecipeModel {
  final String id;
  final String name;
  final String description;
  final List<IngredientModel> ingredients;
  final List<String> instructions;
  final DateTime createdAt;
  final String? imageUrl;
  final String? sourceUrl;
  final String? category;
  final int? prepTimeMinutes;
  final int? cookTimeMinutes;
  final int? servings;
  final double? rating;
  final bool isSaved;
  final String scanTypeName;

  const RecipeModel({
    required this.id,
    required this.name,
    required this.description,
    required this.ingredients,
    required this.instructions,
    required this.createdAt,
    this.imageUrl,
    this.sourceUrl,
    this.category,
    this.prepTimeMinutes,
    this.cookTimeMinutes,
    this.servings,
    this.rating,
    this.isSaved = false,
    this.scanTypeName = 'manual',
  });

  factory RecipeModel.fromEntity(Recipe entity) => RecipeModel(
        id: entity.id,
        name: entity.name,
        description: entity.description,
        ingredients:
            entity.ingredients.map(IngredientModel.fromEntity).toList(),
        instructions: entity.instructions,
        createdAt: entity.createdAt,
        imageUrl: entity.imageUrl,
        sourceUrl: entity.sourceUrl,
        category: entity.category,
        prepTimeMinutes: entity.prepTimeMinutes,
        cookTimeMinutes: entity.cookTimeMinutes,
        servings: entity.servings,
        rating: entity.rating,
        isSaved: entity.isSaved,
        scanTypeName: entity.scanType.name,
      );

  factory RecipeModel.fromJson(Map<String, dynamic> json) => RecipeModel(
        id: json['id'].toString(),
        name: json['title'] as String? ?? json['name'] as String? ?? '',
        description: json['summary'] as String? ?? '',
        ingredients: (json['extendedIngredients'] as List<dynamic>? ?? [])
            .map((e) => IngredientModel.fromJson(e as Map<String, dynamic>))
            .toList(),
        instructions: _parseInstructions(json),
        createdAt: DateTime.now(),
        imageUrl: json['image'] as String?,
        sourceUrl: json['sourceUrl'] as String?,
        category: (json['dishTypes'] as List<dynamic>?)?.firstOrNull?.toString(),
        prepTimeMinutes: json['preparationMinutes'] as int?,
        cookTimeMinutes: json['cookingMinutes'] as int?,
        servings: json['servings'] as int?,
        rating: (json['spoonacularScore'] as num?)?.toDouble(),
      );

  Recipe toEntity() => Recipe(
        id: id,
        name: name,
        description: description,
        ingredients: ingredients.map((e) => e.toEntity()).toList(),
        instructions: instructions,
        createdAt: createdAt,
        imageUrl: imageUrl,
        sourceUrl: sourceUrl,
        category: category,
        prepTimeMinutes: prepTimeMinutes,
        cookTimeMinutes: cookTimeMinutes,
        servings: servings,
        rating: rating,
        isSaved: isSaved,
        scanType: RecipeScanType.values.firstWhere(
          (e) => e.name == scanTypeName,
          orElse: () => RecipeScanType.manual,
        ),
      );

  static List<String> _parseInstructions(Map<String, dynamic> json) {
    final steps = json['analyzedInstructions'] as List<dynamic>?;
    if (steps == null || steps.isEmpty) return [];
    final firstBlock = steps.first as Map<String, dynamic>;
    return (firstBlock['steps'] as List<dynamic>? ?? [])
        .map((s) => (s as Map<String, dynamic>)['step'] as String? ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
  }
}
