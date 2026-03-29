class Routes {
  Routes._();

  static const String home = '/';
  static const String scanner = '/scanner';
  static const String savedRecipes = '/saved';
  static const String recipeDetail = '/recipe/:id';
  static const String settings = '/settings';
  static const String addMart = '/settings/add-mart';
  static const String login = '/login';
  static const String register = '/register';

  static String recipeDetailPath(String id) => '/recipe/$id';
}
