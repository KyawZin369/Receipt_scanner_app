import 'package:flutter/foundation.dart';

/// Drives [GoRouter] `refreshListenable` so redirects run after login/logout/token expiry.
class AuthSessionNotifier extends ChangeNotifier {
  void notifySessionChanged() => notifyListeners();
}
