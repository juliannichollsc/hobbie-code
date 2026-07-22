import 'package:flutter/material.dart';

/// Semantic colour tokens.
///
/// Screens and widgets never reference raw hex values: they read
/// `AppColors.of(context)` (or the `ThemeData` built from these tokens in
/// `app_theme.dart`). Adding a third theme later only means adding another
/// const constructor here.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  /// Brand surface used for the primary call to action.
  final Color accent;

  /// Content drawn on top of [accent].
  final Color onAccent;

  /// Page background behind the photographic backdrop.
  final Color background;

  /// Cards, sheets and any raised container.
  final Color surface;

  /// Same as [surface] but for elements sitting on top of a card.
  final Color surfaceRaised;

  /// Hairlines, dividers and input outlines.
  final Color border;

  /// Border colour once a control has focus.
  final Color borderFocused;

  /// Primary reading colour.
  final Color textPrimary;

  /// Supporting copy, captions and helper text.
  final Color textSecondary;

  /// Placeholders and disabled labels.
  final Color textMuted;

  /// Destructive actions and validation errors.
  final Color danger;

  /// Confirmations and "on route" states.
  final Color success;

  /// Overlay painted over the photographic backdrop so text stays readable.
  final Color backdropScrim;

  /// Overlay painted behind modals and drawers.
  final Color modalScrim;

  /// Route polyline drawn on the map.
  final Color routeLine;

  /// The already-travelled portion of the route.
  final Color routeLineTravelled;

  const AppColors({
    required this.accent,
    required this.onAccent,
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.border,
    required this.borderFocused,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.danger,
    required this.success,
    required this.backdropScrim,
    required this.modalScrim,
    required this.routeLine,
    required this.routeLineTravelled,
  });

  /// Dark theme. Deep slate surfaces keep the photographic backdrop visible
  /// while text stays above the 4.5:1 contrast floor.
  static const AppColors dark = AppColors(
    accent: Color(0xFF34D399),
    onAccent: Color(0xFF04231A),
    background: Color(0xFF0B0F14),
    surface: Color(0xE6141A21),
    surfaceRaised: Color(0xFF1C242E),
    border: Color(0x1FFFFFFF),
    borderFocused: Color(0xFF34D399),
    textPrimary: Color(0xFFF8FAFC),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    danger: Color(0xFFF87171),
    success: Color(0xFF34D399),
    backdropScrim: Color(0xB30B0F14),
    modalScrim: Color(0x99000000),
    routeLine: Color(0xFF34D399),
    routeLineTravelled: Color(0xFF64748B),
  );

  /// Light theme. Deliberately desaturated rather than an inversion of [dark],
  /// so the accent keeps enough contrast on white surfaces.
  static const AppColors light = AppColors(
    accent: Color(0xFF047857),
    onAccent: Color(0xFFFFFFFF),
    background: Color(0xFFF6F8FA),
    surface: Color(0xF2FFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    border: Color(0x1F0F172A),
    borderFocused: Color(0xFF047857),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    danger: Color(0xFFB91C1C),
    success: Color(0xFF047857),
    backdropScrim: Color(0xA6F6F8FA),
    modalScrim: Color(0x66000000),
    routeLine: Color(0xFF047857),
    routeLineTravelled: Color(0xFF94A3B8),
  );

  /// Reads the palette registered on the current theme.
  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>() ?? dark;

  @override
  AppColors copyWith({
    Color? accent,
    Color? onAccent,
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? border,
    Color? borderFocused,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? danger,
    Color? success,
    Color? backdropScrim,
    Color? modalScrim,
    Color? routeLine,
    Color? routeLineTravelled,
  }) {
    return AppColors(
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      border: border ?? this.border,
      borderFocused: borderFocused ?? this.borderFocused,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      danger: danger ?? this.danger,
      success: success ?? this.success,
      backdropScrim: backdropScrim ?? this.backdropScrim,
      modalScrim: modalScrim ?? this.modalScrim,
      routeLine: routeLine ?? this.routeLine,
      routeLineTravelled: routeLineTravelled ?? this.routeLineTravelled,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderFocused: Color.lerp(borderFocused, other.borderFocused, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      success: Color.lerp(success, other.success, t)!,
      backdropScrim: Color.lerp(backdropScrim, other.backdropScrim, t)!,
      modalScrim: Color.lerp(modalScrim, other.modalScrim, t)!,
      routeLine: Color.lerp(routeLine, other.routeLine, t)!,
      routeLineTravelled:
          Color.lerp(routeLineTravelled, other.routeLineTravelled, t)!,
    );
  }
}
