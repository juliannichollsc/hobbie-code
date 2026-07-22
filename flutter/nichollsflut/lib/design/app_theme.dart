import 'package:flutter/material.dart';

import 'motion/page_transitions.dart';
import 'tokens/app_colors.dart';
import 'tokens/app_motion.dart';
import 'tokens/app_spacing.dart';
import 'tokens/app_typography.dart';

/// Builds the two [ThemeData]s from the token files.
///
/// Nothing outside this file hardcodes a colour or a size: screens read the
/// theme, and the theme reads the tokens. Retheming the app is a one-file
/// change.
abstract final class AppTheme {
  static ThemeData dark() => _build(AppColors.dark, Brightness.dark);

  static ThemeData light() => _build(AppColors.light, Brightness.light);

  static ThemeData _build(AppColors colors, Brightness brightness) {
    final textTheme = _textTheme(colors);

    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: colors.accent,
          brightness: brightness,
        ).copyWith(
          primary: colors.accent,
          onPrimary: colors.onAccent,
          surface: colors.surfaceRaised,
          onSurface: colors.textPrimary,
          error: colors.danger,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      extensions: <ThemeExtension<dynamic>>[colors],
      textTheme: textTheme,
      pageTransitionsTheme: AppPageTransitions.theme,
      // InkRipple, not InkSparkle: the sparkle effect is shader-based and
      // rasterises into visible blocky artefacts on the web renderer.
      splashFactory: InkRipple.splashFactory,

      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: colors.textPrimary),
        titleTextStyle: AppTypography.heading.copyWith(
          color: colors.textPrimary,
        ),
      ),

      drawerTheme: DrawerThemeData(
        backgroundColor: colors.background,
        scrimColor: colors.modalScrim,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(
            right: Radius.circular(AppRadius.xl),
          ),
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: colors.modalScrim,
        elevation: 0,
      ),

      dividerTheme: DividerThemeData(
        color: colors.border,
        thickness: 1,
        space: 1,
      ),

      iconTheme: IconThemeData(color: colors.textSecondary, size: 22),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceRaised.withValues(alpha: 0.6),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        hintStyle: AppTypography.body.copyWith(color: colors.textMuted),
        labelStyle: AppTypography.label.copyWith(color: colors.textSecondary),
        floatingLabelStyle: AppTypography.label.copyWith(color: colors.accent),
        helperStyle: AppTypography.bodySmall.copyWith(
          color: colors.textSecondary,
        ),
        errorStyle: AppTypography.bodySmall.copyWith(color: colors.danger),
        border: _outline(colors.border),
        enabledBorder: _outline(colors.border),
        focusedBorder: _outline(colors.borderFocused, width: 2),
        errorBorder: _outline(colors.danger),
        focusedErrorBorder: _outline(colors.danger, width: 2),
        disabledBorder: _outline(colors.border.withValues(alpha: 0.4)),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: colors.onAccent,
          disabledBackgroundColor: colors.textMuted.withValues(alpha: 0.25),
          disabledForegroundColor: colors.textMuted,
          minimumSize: const Size.fromHeight(AppTouch.minTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          elevation: 0,
          textStyle: AppTypography.label.copyWith(fontSize: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.accent,
          minimumSize: const Size(AppTouch.minTarget, AppTouch.minTarget),
          textStyle: AppTypography.label,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.textPrimary,
          minimumSize: const Size.fromHeight(AppTouch.minTarget),
          side: BorderSide(color: colors.border),
          textStyle: AppTypography.label.copyWith(fontSize: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.accent,
        foregroundColor: colors.onAccent,
        elevation: 3,
        focusElevation: 3,
        hoverElevation: 3,
        highlightElevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),

      listTileTheme: ListTileThemeData(
        iconColor: colors.textSecondary,
        textColor: colors.textPrimary,
        minVerticalPadding: AppSpacing.md,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        titleTextStyle: AppTypography.body.copyWith(color: colors.textPrimary),
        subtitleTextStyle: AppTypography.bodySmall.copyWith(
          color: colors.textSecondary,
        ),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.onAccent
              : colors.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.accent
              : colors.border,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),

      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.accent
              : colors.textMuted,
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.surfaceRaised,
        contentTextStyle: AppTypography.bodySmall.copyWith(
          color: colors.textPrimary,
        ),
        actionTextColor: colors.accent,
        behavior: SnackBarBehavior.floating,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.accent,
        linearTrackColor: colors.border,
        circularTrackColor: colors.border,
      ),

      // Ripples on a photographic backdrop read as muddy; press feedback comes
      // from the scale animation in `Pressable` instead.
      splashColor: colors.accent.withValues(alpha: 0.12),
      highlightColor: Colors.transparent,
    );
  }

  static OutlineInputBorder _outline(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  static TextTheme _textTheme(AppColors colors) {
    final primary = colors.textPrimary;
    final secondary = colors.textSecondary;
    return TextTheme(
      displaySmall: AppTypography.display.copyWith(color: primary),
      headlineSmall: AppTypography.title.copyWith(color: primary),
      titleMedium: AppTypography.heading.copyWith(color: primary),
      titleSmall: AppTypography.label.copyWith(color: primary),
      bodyLarge: AppTypography.body.copyWith(color: primary),
      bodyMedium: AppTypography.bodySmall.copyWith(color: secondary),
      labelLarge: AppTypography.label.copyWith(color: primary),
      labelMedium: AppTypography.bodySmall.copyWith(color: secondary),
      labelSmall: AppTypography.overline.copyWith(color: colors.textMuted),
    );
  }
}

/// Convenience accessors so widgets read `context.colors` / `context.motion`
/// instead of repeating `Theme.of(context).extension<...>()`.
extension AppThemeContext on BuildContext {
  AppColors get colors => AppColors.of(this);

  TextTheme get text => Theme.of(this).textTheme;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  bool get reducedMotion => AppMotion.reduced(this);
}
