import 'package:flutter/material.dart';

import '../../design/app_theme.dart';
import '../../design/tokens/app_spacing.dart';

/// The app's one card surface.
///
/// Because content sits on top of a photograph, the card blurs what is behind
/// it and lays a semi-opaque tint over the result. That keeps the backdrop
/// present without ever letting it compete with the text.
class AppSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// Sheets and dialogs use the taller elevation step.
  final bool raised;

  const AppSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
    this.radius = AppRadius.lg,
    this.raised = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final borderRadius = BorderRadius.circular(radius);

    // A Material rather than a DecoratedBox: ListTile, InkWell and anything
    // else that paints ink looks for the nearest Material ancestor, and a
    // coloured box in between would swallow those splashes.
    //
    // There is deliberately no BackdropFilter here. Frosting each surface looked
    // good in isolation, but a screen like Settings puts four cards plus the
    // navigation bar on screen at once, and every BackdropFilter forces a save
    // layer and blurs everything behind it once per frame. That was enough to
    // make navigating between tabs visibly stutter. The surface colours are
    // already 90–95% opaque, so dropping the blur costs almost nothing to look
    // at and gives the frame budget back.
    final Widget surface = Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(color: colors.border),
      ),
      child: Padding(padding: padding, child: child),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.45 : 0.12),
            blurRadius: raised ? AppElevation.blurHigh : AppElevation.blurLow,
            offset: Offset(0, raised ? AppElevation.offsetHigh : AppElevation.offsetLow),
          ),
        ],
      ),
      child: surface,
    );
  }
}

/// The photographic backdrop shared by every screen.
///
/// The image is covered by a vertical scrim that is strongest where text sits,
/// which is what lets the same photo work under both themes.
class AppBackdrop extends StatelessWidget {
  final Widget child;
  final String imageAsset;

  const AppBackdrop({
    super.key,
    required this.child,
    required this.imageAsset,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        image: DecorationImage(
          image: AssetImage(imageAsset),
          fit: BoxFit.cover,
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.backdropScrim,
              colors.backdropScrim.withValues(alpha: 0.72),
              colors.backdropScrim,
            ],
            stops: const [0, 0.45, 1],
          ),
        ),
        // A transparent Material so descendants have somewhere to paint their
        // ink. The photo and its scrim are opaque boxes, and any ListTile or
        // InkWell below them would otherwise reach past to the Scaffold's
        // Material and have its splash hidden behind them.
        child: Material(type: MaterialType.transparency, child: child),
      ),
    );
  }
}

/// An overline used to introduce a group of related rows.
class AppSectionLabel extends StatelessWidget {
  final String text;

  const AppSectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Text(
        text.toUpperCase(),
        style: context.text.labelSmall,
      ),
    );
  }
}
