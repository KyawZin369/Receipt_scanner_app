import '../../../core/mock/mock_recipes.dart';
import '../../../domain/entities/recipe.dart';

/// Abstract contract for local recipe storage.
/// The concrete [RecipeLocalDatasourceImpl] will be wired once the real
/// backend / offline-cache strategy is decided.
abstract class RecipeLocalDatasource {
  List<Recipe> getSavedRecipes();
  Future<void> saveRecipe(Recipe recipe);
  Future<void> deleteRecipe(String id);
  Recipe? getRecipeById(String id);
}

/// Temporary in-memory stub that returns mock data so the UI works
/// without a real backend. Replace with the real implementation later.
class RecipeLocalDatasourceStub implements RecipeLocalDatasource {
  final List<Recipe> _store = List.from(MockRecipes.saved);

  @override
  List<Recipe> getSavedRecipes() =>
      List.unmodifiable(_store)..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<void> saveRecipe(Recipe recipe) async {
    _store.removeWhere((r) => r.id == recipe.id);
    _store.add(recipe.copyWith(isSaved: true));
  }

  @override
  Future<void> deleteRecipe(String id) async {
    _store.removeWhere((r) => r.id == id);
  }

  @override
  Recipe? getRecipeById(String id) {
    try {
      return _store.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }
}
