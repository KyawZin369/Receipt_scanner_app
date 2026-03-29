import '../../domain/entities/ingredient.dart';

/// JSON-only data model — Hive storage retired for ingredients.
class IngredientModel {
  final String name;
  final String amount;
  final String unit;
  final String? notes;
  final String? imageUrl;

  const IngredientModel({
    required this.name,
    required this.amount,
    required this.unit,
    this.notes,
    this.imageUrl,
  });

  factory IngredientModel.fromEntity(Ingredient entity) => IngredientModel(
        name: entity.name,
        amount: entity.amount,
        unit: entity.unit,
        notes: entity.notes,
        imageUrl: entity.imageUrl,
      );

  factory IngredientModel.fromJson(Map<String, dynamic> json) => IngredientModel(
        name: json['name'] as String? ?? '',
        amount: json['amount']?.toString() ?? '',
        unit: json['unit'] as String? ?? '',
        notes: json['notes'] as String?,
        imageUrl: json['image'] as String?,
      );

  Ingredient toEntity() => Ingredient(
        name: name,
        amount: amount,
        unit: unit,
        notes: notes,
        imageUrl: imageUrl,
      );
}
