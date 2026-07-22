import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Motion tokens: one rhythm for the whole app.
///
/// Durations follow the platform guidance of 150–300ms for micro-interactions
/// and at most ~400ms for full screen transitions. Exits run at roughly 65% of
/// their entrance so dismissing never feels sluggish.
abstract final class AppDuration {
  /// Press feedback, switches, colour changes.
  static const Duration instant = Duration(milliseconds: 120);

  /// Default micro-interaction.
  static const Duration fast = Duration(milliseconds: 180);

  /// Cards appearing, sheets expanding.
  static const Duration medium = Duration(milliseconds: 260);

  /// Screen transitions.
  static const Duration slow = Duration(milliseconds: 340);

  /// Reverse of a screen transition.
  static const Duration slowReverse = Duration(milliseconds: 220);

  /// Delay between consecutive items in a staggered list.
  static const Duration stagger = Duration(milliseconds: 45);
}

/// Easing curves. Entrances decelerate, exits accelerate, and anything the user
/// drags uses a spring so it settles naturally.
abstract final class AppCurves {
  /// Elements entering the screen.
  static const Curve enter = Curves.easeOutCubic;

  /// Elements leaving the screen.
  static const Curve exit = Curves.easeInCubic;

  /// Elements that both enter and leave (crossfades, size changes).
  static const Curve standard = Curves.easeInOutCubic;

  /// Playful settle for press feedback and sheets.
  static const Curve spring = Curves.easeOutBack;

  /// Camera moves and map follow.
  static const Curve camera = Curves.easeInOutSine;
}

/// Reduced-motion helpers.
///
/// The OS-level "reduce motion" setting is honoured everywhere: animations are
/// collapsed to near-zero rather than removed, so widgets that depend on an
/// animation completing still fire their callbacks.
abstract final class AppMotion {
  /// Whether the user asked the system to minimise animation.
  static bool reduced(BuildContext context) {
    return MediaQuery.maybeDisableAnimationsOf(context) ??
        SchedulerBinding.instance.platformDispatcher.accessibilityFeatures
            .disableAnimations;
  }

  /// Returns [duration], or a single frame when reduced motion is on.
  static Duration duration(BuildContext context, Duration duration) {
    return reduced(context) ? Duration.zero : duration;
  }

  /// Returns the stagger delay for item [index], or zero under reduced motion.
  ///
  /// The delay is capped so long lists do not leave the last item waiting.
  static Duration staggerFor(
    BuildContext context,
    int index, {
    int maxSteps = 8,
  }) {
    if (reduced(context)) return Duration.zero;
    final steps = index.clamp(0, maxSteps);
    return AppDuration.stagger * steps;
  }
}
