/// Spacing, radius and elevation scales.
///
/// Every gap, padding and corner in the app comes from one of these steps, so
/// vertical rhythm stays consistent instead of drifting into arbitrary values.
abstract final class AppSpacing {
  /// 4dp — icon-to-label gaps.
  static const double xs = 4;

  /// 8dp — the base step of the rhythm.
  static const double sm = 8;

  /// 12dp — inner padding of compact controls.
  static const double md = 12;

  /// 16dp — default gutter and card padding.
  static const double lg = 16;

  /// 24dp — spacing between form fields and card sections.
  static const double xl = 24;

  /// 32dp — spacing between screen sections.
  static const double xxl = 32;

  /// 48dp — top and bottom breathing room on auth screens.
  static const double xxxl = 48;

  /// Horizontal inset used on phones.
  static const double screenGutter = 20;

  /// Widest a column of content is allowed to get.
  ///
  /// Every screen shares this, so a phone-sized layout and a desktop browser
  /// look like the same app instead of one stretching and the other not. It is
  /// also what keeps forms and paragraphs at a readable measure: a single input
  /// spanning 1400px is harder to scan, not easier.
  static const double contentMaxWidth = 560;
}

/// Corner radii. Larger surfaces get larger radii so the curvature reads as
/// consistent regardless of the element's size.
abstract final class AppRadius {
  /// Chips, badges and inline pills.
  static const double sm = 10;

  /// Inputs and buttons.
  static const double md = 14;

  /// Cards.
  static const double lg = 20;

  /// Bottom sheets.
  static const double xl = 28;

  /// Fully rounded.
  static const double full = 999;
}

/// Blur/offset pairs for the single elevation ramp used across the app.
abstract final class AppElevation {
  /// Resting cards.
  static const double blurLow = 18;
  static const double offsetLow = 6;

  /// Sheets and dialogs.
  static const double blurHigh = 32;
  static const double offsetHigh = 12;
}

/// Minimum hit area required by both platform guidelines (44pt iOS / 48dp
/// Android). Controls smaller than this must expand their tap target.
abstract final class AppTouch {
  static const double minTarget = 48;
}
