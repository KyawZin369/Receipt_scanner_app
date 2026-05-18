class Routes {
  Routes._();

  /// Shell tab roots use non-`/` paths so StatefulShellRoute matches reliably.
  static const String home = '/home';
  static const String income = '/income';
  /// Keep outside `/income/*` to avoid clashing with the Income tab route `/income`.
  static const String addIncome = '/add-income';
  static const String scanner = '/scanner';
  static const String savedRecipes = '/saved';
  static const String profile = '/profile';
  static const String recipeDetail = '/recipe/:id';
  static const String receiptDetail = '/receipt/detail';
  static const String settings = '/settings';
  static const String addMart = '/settings/add-mart';
  static const String login = '/login';
  static const String register = '/register';

  /// [StatefulShellRoute] branch order (must match [AppRouter] branches).
  static const int shellTabHome = 0;
  static const int shellTabIncome = 1;
  static const int shellTabBrowse = 2;
  static const int shellTabProfile = 3;

  static String recipeDetailPath(String id) => '/recipe/$id';
}
