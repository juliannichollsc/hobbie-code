import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/network/auth_token_store.dart';
import '../design/motion/page_transitions.dart';
import '../screens/home/home.dart';
import '../screens/login/login.dart';
import '../screens/profile/profile.dart';
import '../screens/register/register.dart';
import '../screens/settings/settings.dart';
import '../screens/verify/verify.dart';
import '../widget/shared/firm.dart';
import '../widget/shared/shell.dart';

/// Every navigable location in the app.
///
/// Paths live in one place so a rename cannot leave a `context.go('/typo')`
/// behind, and every screen stays deep-linkable.
abstract final class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String verify = '/verify';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String settings = '/settings';

  /// Screens reachable without a session.
  static const Set<String> public = {login, register, verify};
}

/// Builds the router and keeps it in sync with the session.
///
/// Wrapped in a class rather than exposed as a global so the redirect can
/// depend on the token store that was actually wired up, and so the listener is
/// disposed with the app.
class AppRouter {
  final AuthTokenStore _tokenStore;
  late final GoRouter router;

  AppRouter({required AuthTokenStore tokenStore}) : _tokenStore = tokenStore {
    router = GoRouter(
      initialLocation: AppRoutes.login,
      // Re-running the redirect when the session changes is what pushes the
      // user out of the app the moment their token is dropped.
      refreshListenable: _tokenStore.isAuthenticated,
      redirect: _redirect,
      routes: _routes,
    );
  }

  void dispose() => router.dispose();

  String? _redirect(BuildContext context, GoRouterState state) {
    final signedIn = _tokenStore.isAuthenticated.value;
    final goingSomewherePublic = AppRoutes.public.contains(
      state.matchedLocation,
    );

    if (!signedIn && !goingSomewherePublic) return AppRoutes.login;
    if (signedIn && goingSomewherePublic) return AppRoutes.home;
    return null;
  }

  static final List<RouteBase> _routes = <RouteBase>[
    GoRoute(
      path: AppRoutes.login,
      pageBuilder: (context, state) => AppPageTransitions.page(
        state: state,
        transition: AppTransition.fade,
        child: const FirmWidget(child: LoginScreen()),
      ),
    ),
    GoRoute(
      path: AppRoutes.register,
      pageBuilder: (context, state) => AppPageTransitions.page(
        state: state,
        transition: AppTransition.forward,
        child: const FirmWidget(child: RegisterScreen()),
      ),
    ),
    GoRoute(
      path: AppRoutes.verify,
      pageBuilder: (context, state) => AppPageTransitions.page(
        state: state,
        // Verification sits "on top of" registration rather than after it.
        transition: AppTransition.upward,
        child: FirmWidget(
          child: VerifyScreen(email: state.uri.queryParameters['email'] ?? ''),
        ),
      ),
    ),

    // The shell keeps one Navigator per tab, so switching tabs preserves each
    // branch's scroll position and form state.
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              pageBuilder: (context, state) => AppPageTransitions.page(
                state: state,
                transition: AppTransition.lateral,
                child: const FirmWidget(child: HomeScreen()),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              pageBuilder: (context, state) => AppPageTransitions.page(
                state: state,
                transition: AppTransition.lateral,
                child: const FirmWidget(child: ProfileScreen()),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.settings,
              pageBuilder: (context, state) => AppPageTransitions.page(
                state: state,
                transition: AppTransition.lateral,
                child: const FirmWidget(child: SettingsScreen()),
              ),
            ),
          ],
        ),
      ],
    ),
  ];
}
