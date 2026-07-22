import 'package:flutter/material.dart';

/// Type scale.
///
/// The app deliberately uses the platform's own UI font (Roboto on Android, SF
/// on iOS) instead of bundling a webfont: it renders natively, respects the
/// user's Dynamic Type setting and ships nothing extra. Hierarchy comes from
/// size and weight, which is what this scale defines.
abstract final class AppTypography {
  /// Screen titles on auth and detail screens.
  static const TextStyle display = TextStyle(
    fontSize: 30,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  /// Card headers.
  static const TextStyle title = TextStyle(
    fontSize: 22,
    height: 1.25,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
  );

  /// Section headers inside a card.
  static const TextStyle heading = TextStyle(
    fontSize: 17,
    height: 1.3,
    fontWeight: FontWeight.w600,
  );

  /// Default reading size. 16px keeps mobile text legible and avoids iOS
  /// auto-zoom on focus.
  static const TextStyle body = TextStyle(
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w400,
  );

  /// Supporting copy and list subtitles.
  static const TextStyle bodySmall = TextStyle(
    fontSize: 14,
    height: 1.45,
    fontWeight: FontWeight.w400,
  );

  /// Field labels and buttons.
  static const TextStyle label = TextStyle(
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  /// Overlines above a group of settings.
  static const TextStyle overline = TextStyle(
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
  );

  /// Distances, durations and codes. Tabular figures stop the layout from
  /// jittering while a value counts up or down.
  static const TextStyle numeric = TextStyle(
    fontSize: 18,
    height: 1.2,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
  );
}
