import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../tokens/app_motion.dart';

/// Entrance choreography for content inside a screen.
///
/// Screens describe *what* animates; the timing, easing and stagger rhythm live
/// here, so the whole app moves to the same beat. Every helper is a no-op under
/// reduced motion.
extension AppEntrance on Widget {
  /// Fades and lifts a single element into place.
  ///
  /// [index] positions the element in a staggered sequence — pass the item's
  /// position in the column and the delay is derived from the motion tokens.
  Widget entrance(
    BuildContext context, {
    int index = 0,
    double offsetY = 16,
    Duration? delay,
  }) {
    if (AppMotion.reduced(context)) return this;
    return animate(delay: delay ?? AppMotion.staggerFor(context, index))
        .fadeIn(duration: AppDuration.medium, curve: AppCurves.enter)
        .moveY(
          begin: offsetY,
          end: 0,
          duration: AppDuration.medium,
          curve: AppCurves.enter,
        );
  }

  /// Entrance for a card or sheet: the lift is paired with a subtle scale so
  /// the surface reads as coming toward the viewer.
  Widget surfaceEntrance(BuildContext context, {Duration? delay}) {
    if (AppMotion.reduced(context)) return this;
    return animate(delay: delay ?? Duration.zero)
        .fadeIn(duration: AppDuration.medium, curve: AppCurves.enter)
        .scaleXY(
          begin: 0.97,
          end: 1,
          duration: AppDuration.slow,
          curve: AppCurves.enter,
        )
        .moveY(
          begin: 12,
          end: 0,
          duration: AppDuration.slow,
          curve: AppCurves.enter,
        );
  }

  /// Draws attention to a value that just changed, without moving it.
  Widget pulse(BuildContext context) {
    if (AppMotion.reduced(context)) return this;
    return animate()
        .scaleXY(
          begin: 1,
          end: 1.06,
          duration: AppDuration.fast,
          curve: AppCurves.enter,
        )
        .then()
        .scaleXY(
          begin: 1.06,
          end: 1,
          duration: AppDuration.fast,
          curve: AppCurves.standard,
        );
  }
}

/// Applies a staggered [AppEntrance.entrance] to each child in order.
///
/// Use for form fields, settings rows and any vertical list built eagerly.
List<Widget> staggered(
  BuildContext context,
  List<Widget> children, {
  int startIndex = 0,
}) {
  return List<Widget>.generate(
    children.length,
    (i) => children[i].entrance(context, index: startIndex + i),
  );
}
