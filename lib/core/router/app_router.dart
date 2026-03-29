import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/recipe.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/recipe_detail/presentation/pages/recipe_detail_page.dart';
import '../../features/saved_recipes/presentation/pages/saved_recipes_page.dart';
import '../../features/scanner/presentation/pages/scanner_page.dart';
import '../../features/settings/presentation/pages/add_mart_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../auth/auth_session_notifier.dart';
import '../di/injection.dart';
import '../theme/app_colors.dart';
import 'routes.dart';

class AppRouter {
  AppRouter._();

  static GoRouter? _router;

  static GoRouter get router {
    final r = _router;
    if (r == null) {
      throw StateError('Call AppRouter.configure() after setupDependencies() in main.dart');
    }
    return r;
  }

  /// Builds [GoRouter] with auth [redirect] and [refreshListenable] (call once from `main`).
  static void configure(AuthSessionNotifier authNotifier) {
    _router = GoRouter(
      initialLocation: sl<AuthRepository>().currentSession != null
          ? Routes.home
          : Routes.login,
      debugLogDiagnostics: false,
      refreshListenable: authNotifier,
      redirect: (context, state) {
        final loggedIn = sl<AuthRepository>().currentSession != null;
        final loc = state.matchedLocation;
        final isAuthPage =
            loc == Routes.login || loc == Routes.register;
        if (!loggedIn && !isAuthPage) {
          return Routes.login;
        }
        if (loggedIn && isAuthPage) {
          return Routes.home;
        }
        return null;
      },
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => _MainShell(shell: shell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: Routes.home,
                  name: 'home',
                  builder: (_, __) => const HomePage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: Routes.savedRecipes,
                  name: 'saved',
                  builder: (_, __) => const SavedRecipesPage(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: Routes.scanner,
          name: 'scanner',
          builder: (_, __) => const ScannerPage(),
        ),
        GoRoute(
          path: Routes.recipeDetail,
          name: 'recipeDetail',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            final recipe = state.extra as Recipe?;
            return RecipeDetailPage(recipeId: id, recipe: recipe);
          },
        ),
        GoRoute(
          path: Routes.settings,
          name: 'settings',
          builder: (_, __) => const SettingsPage(),
        ),
        GoRoute(
          path: Routes.addMart,
          name: 'addMart',
          builder: (_, __) => const AddMartPage(),
        ),
        GoRoute(
          path: Routes.login,
          name: 'login',
          builder: (_, __) => const LoginPage(),
        ),
        GoRoute(
          path: Routes.register,
          name: 'register',
          builder: (_, __) => const RegisterPage(),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(child: Text('Page not found: ${state.error}')),
      ),
    );
  }
}

class _MainShell extends StatelessWidget {
  const _MainShell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: _BottomNav(
        currentIndex: shell.currentIndex,
        onTap: (i) => shell.goBranch(
          i,
          initialLocation: i == shell.currentIndex,
        ),
      ),
      floatingActionButton: _ScanFab(
        onTap: () => context.push(Routes.scanner),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.currentIndex, required this.onTap});
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B6EF3).withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: _NavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Home',
                  isActive: currentIndex == 0,
                  onTap: () => onTap(0),
                ),
              ),
              const SizedBox(width: 72),
              Expanded(
                child: _NavItem(
                  icon: Icons.receipt_long_outlined,
                  activeIcon: Icons.receipt_long_rounded,
                  label: 'Browse',
                  isActive: currentIndex == 1,
                  onTap: () => onTap(1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color: isActive ? AppColors.primary : AppColors.textHint,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? AppColors.primary : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanFab extends StatelessWidget {
  const _ScanFab({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1B6EF3), Color(0xFF48A4F8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Icon(
          Icons.document_scanner_outlined,
          color: Colors.white,
          size: 26,
        ),
      ),
    );
  }
}
