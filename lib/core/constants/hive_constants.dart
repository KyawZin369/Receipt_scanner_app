class HiveConstants {
  HiveConstants._();

  // ── Box names ─────────────────────────────────────────────────────────────
  /// Stores the currently logged-in [UserModel] (login data only).
  static const String userBox = 'user_box';

  /// Key inside [userBox] for the active session document.
  static const String sessionKey = 'session';

  // ── Hive type IDs — must be unique across the entire app ─────────────────
  // IDs 0 and 1 are retired (RecipeModel, IngredientModel moved to backend).
  static const int userModelTypeId = 2;
}
