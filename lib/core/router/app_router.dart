import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/recipe.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/income/presentation/pages/add_income_page.dart';
import '../../features/income/presentation/pages/income_page.dart';
import '../../features/recipe_detail/presentation/pages/recipe_detail_page.dart';
import '../../features/receipt_detail/presentation/pages/receipt_detail_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/saved_recipes/presentation/pages/saved_recipes_page.dart';
import '../../features/scanner/presentation/pages/scanner_page.dart';
import '../../features/settings/presentation/pages/add_mart_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../auth/auth_session_notifier.dart';
import '../di/injection.dart';
import '../theme/app_colors.dart';
import '../../domain/entities/scanned_receipt.dart';
import 'routes.dart';

class AppRouter {
  AppRouter._();

  static GoRouter? _router;

  static GoRouter get router {
    final r = _router;
    if (r == null) {
      throw StateError(
        'Call AppRouter.configure() after setupDependencies() in main.dart',
      );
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
        final isAuthPage = loc == Routes.login || loc == Routes.register;
        if (!loggedIn && !isAuthPage) {
          return Routes.login;
        }
        if (loggedIn && isAuthPage) {
          return Routes.home;
        }
        if (loggedIn && (loc == '/' || loc.isEmpty)) {
          return Routes.home;
        }
        return null;
      },
      routes: [
        GoRoute(
          path: Routes.addIncome,
          name: 'addIncome',
          builder: (_, __) => const AddIncomePage(),
        ),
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
                  path: Routes.income,
                  name: 'income',
                  builder: (_, __) => const IncomePage(),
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
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: Routes.profile,
                  name: 'profile',
                  builder: (_, __) => const ProfilePage(),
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
          path: Routes.receiptDetail,
          name: 'receiptDetail',
          builder: (context, state) {
            final receipt = state.extra as ScannedReceipt;
            return ReceiptDetailPage(receipt: receipt);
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
      errorBuilder: (context, state) =>
          Scaffold(body: Center(child: Text('Page not found: ${state.error}'))),
    );
  }
}

void _onShellTabSelected(StatefulNavigationShell shell, int index) {
  shell.goBranch(
    index,
    initialLocation: index == shell.currentIndex,
  );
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
        onTabTap: (i) => _onShellTabSelected(shell, i),
        onScanTap: () => context.push(Routes.scanner),
      ),
    );
  }
}

/// Rounded floating bar with a smooth top-center notch (reference-style dock).
class _FloatingNavClipper extends CustomClipper<Path> {
  const _FloatingNavClipper({
    required this.cornerRadius,
    required this.notchRadius,
  });

  final double cornerRadius;
  final double notchRadius;

  @override
  Path getClip(Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    final shell = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, w, h),
          Radius.circular(cornerRadius),
        ),
      );

    final bite = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(cx, -6), radius: notchRadius),
      );

    return Path.combine(PathOperation.difference, shell, bite);
  }

  @override
  bool shouldReclip(covariant _FloatingNavClipper oldClipper) {
    return oldClipper.cornerRadius != cornerRadius ||
        oldClipper.notchRadius != notchRadius;
  }
}

/// Floating pill bar + top notch + animated tabs (Home+Income | FAB | Browse+Profile).
class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.currentIndex,
    required this.onTabTap,
    required this.onScanTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTabTap;
  final VoidCallback onScanTap;

  static const double _barH = 58;
  static const double _pillR = 26;
  static const double _notchR = 34;
  static const double _fabSize = 56;
  static const double _fabOverlap = 26;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final stackH = _barH + _fabOverlap;

    return Padding(
      padding: EdgeInsets.fromLTRB(18, 0, 18, 12 + bottomInset),
      child: SizedBox(
        height: stackH,
        width: double.infinity,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            // Soft shadow (full pill; notch shadow comes from FAB + bar edge)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: _barH,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(_pillR),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF1A2744).withValues(alpha: 0.12),
                      blurRadius: 28,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: const Color(0xFF1A2744).withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: _barH,
              child: ClipPath(
                clipper: const _FloatingNavClipper(
                  cornerRadius: _pillR,
                  notchRadius: _notchR,
                ),
                child: ColoredBox(
                  color: AppColors.surface,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 2,
                          child: Row(
                            children: [
                              Expanded(
                                child: _NavItem(
                                  icon: Icons.home_outlined,
                                  activeIcon: Icons.home_rounded,
                                  label: 'Home',
                                  isActive:
                                      currentIndex == Routes.shellTabHome,
                                  onTap: () => onTabTap(Routes.shellTabHome),
                                ),
                              ),
                              Expanded(
                                child: _NavItem(
                                  icon: Icons.trending_up_outlined,
                                  activeIcon: Icons.trending_up_rounded,
                                  label: 'Income',
                                  isActive:
                                      currentIndex == Routes.shellTabIncome,
                                  onTap: () => onTabTap(Routes.shellTabIncome),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 72),
                        Expanded(
                          flex: 2,
                          child: Row(
                            children: [
                              Expanded(
                                child: _NavItem(
                                  icon: Icons.receipt_long_outlined,
                                  activeIcon: Icons.receipt_long_rounded,
                                  label: 'Browse',
                                  isActive:
                                      currentIndex == Routes.shellTabBrowse,
                                  onTap: () =>
                                      onTabTap(Routes.shellTabBrowse),
                                ),
                              ),
                              Expanded(
                                child: _NavItem(
                                  icon: Icons.person_outline_rounded,
                                  activeIcon: Icons.person_rounded,
                                  label: 'Profile',
                                  isActive:
                                      currentIndex == Routes.shellTabProfile,
                                  onTap: () =>
                                      onTabTap(Routes.shellTabProfile),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: _barH - _fabOverlap,
              child: _ScanCenterButton(onTap: onScanTap),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tab with animated color, scale, and label weight (reference-style grey ↔ black).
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

  static const Color _inactive = AppColors.textHint;
  static const Color _active = AppColors.textPrimary;

  @override
  Widget build(BuildContext context) {
    final iconColor = isActive ? _active : _inactive;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        splashColor: AppColors.primary.withValues(alpha: 0.12),
        highlightColor: AppColors.primary.withValues(alpha: 0.06),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: isActive ? 1.08 : 1.0,
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, anim) {
                    return FadeTransition(opacity: anim, child: child);
                  },
                  child: Icon(
                    isActive ? activeIcon : icon,
                    key: ValueKey<bool>(isActive),
                    color: iconColor,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                style: TextStyle(
                  fontSize: 11,
                  letterSpacing: 0.2,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: iconColor,
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Center dock button: dark circle + tap scale (matches reference FAB tone).
class _ScanCenterButton extends StatefulWidget {
  const _ScanCenterButton({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_ScanCenterButton> createState() => _ScanCenterButtonState();
}

class _ScanCenterButtonState extends State<_ScanCenterButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 140),
  );

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = Tween<double>(begin: 1, end: 0.9).animate(
      CurvedAnimation(parent: _press, curve: Curves.easeInOut),
    );

    return Semantics(
      button: true,
      label: 'Scan receipt',
      child: GestureDetector(
        onTapDown: (_) => _press.forward(),
        onTapCancel: () => _press.reverse(),
        onTap: () {
          _press.reverse();
          widget.onTap();
        },
        child: AnimatedBuilder(
          animation: _press,
          builder: (context, child) {
            return Transform.scale(
              scale: scale.value,
              child: child,
            );
          },
          child: Container(
            width: _BottomNav._fabSize,
            height: _BottomNav._fabSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF2A2F3D),
              border: Border.all(color: AppColors.surface, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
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
        ),
      ),
    );
  }
}
