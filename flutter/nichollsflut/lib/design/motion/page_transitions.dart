import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../tokens/app_motion.dart';

/// Screen-to-screen motion.
///
/// Direction carries meaning: moving forward through a flow pushes content in
/// from the trailing edge, moving between sibling tabs fades through a shared
/// axis, and modal-like screens rise from the bottom. Reduced motion collapses
/// every variant to a plain crossfade.
enum AppTransition {
  /// Forward navigation inside a flow (login → register → verify).
  forward,

  /// Lateral movement between peers, e.g. shell branches.
  lateral,

  /// Content that conceptually sits above the current screen.
  upward,

  /// No spatial meaning to convey.
  fade,
}

abstract final class AppPageTransitions {
  /// Applied to any route pushed by the framework rather than by `go_router`.
  static const PageTransitionsTheme theme = PageTransitionsTheme(
    builders: <TargetPlatform, PageTransitionsBuilder>{
      TargetPlatform.android: _SharedAxisTransitionBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: _SharedAxisTransitionBuilder(),
      TargetPlatform.linux: _SharedAxisTransitionBuilder(),
    },
  );

  /// Wraps [child] in a `go_router` page using the given [transition].
  static CustomTransitionPage<void> page({
    required GoRouterState state,
    required Widget child,
    AppTransition transition = AppTransition.forward,
  }) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: AppDuration.slow,
      reverseTransitionDuration: AppDuration.slowReverse,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return buildTransition(
          context: context,
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          transition: transition,
          child: child,
        );
      },
    );
  }

  /// The shared implementation behind [page] and [_SharedAxisTransitionBuilder].
  static Widget buildTransition({
    required BuildContext context,
    required Animation<double> animation,
    required Animation<double> secondaryAnimation,
    required Widget child,
    AppTransition transition = AppTransition.forward,
  }) {
    // Honour the accessibility setting: content still swaps, it just does not
    // travel across the screen.
    if (AppMotion.reduced(context) || transition == AppTransition.fade) {
      return FadeTransition(opacity: animation, child: child);
    }

    final Offset enterFrom;
    final Offset exitTo;
    switch (transition) {
      case AppTransition.forward:
        enterFrom = const Offset(0.16, 0);
        exitTo = const Offset(-0.08, 0);
      case AppTransition.lateral:
        enterFrom = const Offset(0.06, 0);
        exitTo = const Offset(-0.06, 0);
      case AppTransition.upward:
        enterFrom = const Offset(0, 0.10);
        exitTo = const Offset(0, -0.04);
      case AppTransition.fade:
        enterFrom = Offset.zero;
        exitTo = Offset.zero;
    }

    final enter = CurvedAnimation(parent: animation, curve: AppCurves.enter);
    final exit = CurvedAnimation(
      parent: secondaryAnimation,
      curve: AppCurves.exit,
    );

    // The outgoing screen slides slightly the *other* way and dims, which is
    // what makes the pair read as one continuous movement rather than two
    // unrelated animations.
    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset.zero,
        end: exitTo,
      ).animate(exit),
      child: FadeTransition(
        opacity: Tween<double>(begin: 1, end: 0.6).animate(exit),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: enterFrom,
            end: Offset.zero,
          ).animate(enter),
          child: FadeTransition(opacity: enter, child: child),
        ),
      ),
    );
  }
}

/// Bridges [AppPageTransitions] into `MaterialApp`'s per-platform builder API.
class _SharedAxisTransitionBuilder extends PageTransitionsBuilder {
  const _SharedAxisTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T>? route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return AppPageTransitions.buildTransition(
      context: context,
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
  }
}
