class ApiConstants {
  ApiConstants._();

  // Endpoints
  static const String searchRecipes = '/recipes/complexSearch';
  static const String recipeInfo = '/recipes/{id}/information';
  static const String ingredientSearch = '/food/ingredients/search';

  // Query params
  static const String apiKeyParam = 'apiKey';
  static const String queryParam = 'query';
  static const String numberParam = 'number';
  static const String offsetParam = 'offset';
}
