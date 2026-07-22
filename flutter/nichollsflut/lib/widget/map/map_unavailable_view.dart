import 'package:flutter/material.dart';

import '../../design/app_theme.dart';
import '../../design/motion/entrance.dart';
import '../../design/tokens/app_spacing.dart';
import '../../il8n/app_localizations.dart';
import '../shared/app_surface.dart';

/// What the map area shows when no Google Maps key is configured.
///
/// Without this the user gets Flutter's red error box, which reads like the
/// project is broken when in fact it is doing exactly what it should: the key
/// is deliberately left as `YOUR_API_KEY` in the repository. This says so, and
/// points at the two files that need editing.
class MapUnavailableView extends StatelessWidget {
  const MapUnavailableView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.screenGutter),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: AppSurface(
            raised: true,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.xxl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _FoldedMapMark().surfaceEntrance(context),
                const SizedBox(height: AppSpacing.xl),

                Text(
                  l10n.mapKeyMissingTitle,
                  textAlign: TextAlign.center,
                  style: context.text.headlineSmall,
                ).entrance(context, index: 1),
                const SizedBox(height: AppSpacing.md),

                Text(
                  l10n.mapKeyMissingBody,
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium,
                ).entrance(context, index: 2),
                const SizedBox(height: AppSpacing.xl),

                const _FileHint(
                  'android/app/src/main/AndroidManifest.xml',
                ).entrance(context, index: 3),
                const SizedBox(height: AppSpacing.sm),
                const _FileHint(
                  'ios/Runner/AppDelegate.swift',
                ).entrance(context, index: 4),
                const SizedBox(height: AppSpacing.lg),

                Text(
                  l10n.mapKeyMissingHint,
                  textAlign: TextAlign.center,
                  style: context.text.labelMedium,
                ).entrance(context, index: 5),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The illustration: a folded map with a "no location" pin over it.
///
/// Drawn from icons rather than shipped as an asset, so it inherits the theme's
/// colours and stays crisp at any density.
class _FoldedMapMark extends StatelessWidget {
  const _FoldedMapMark();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      height: 108,
      width: 132,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // A soft halo keeps the mark from floating on the card.
          Container(
            height: 96,
            width: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.accent.withValues(alpha: 0.10),
            ),
          ),
          Icon(Icons.map_outlined, size: 78, color: colors.textMuted),
          Positioned(
            top: 4,
            right: 14,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.surfaceRaised,
                border: Border.all(color: colors.border),
              ),
              child: Icon(
                Icons.key_off_outlined,
                size: 26,
                color: colors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A monospaced path chip, so the file to edit is unmistakable.
class _FileHint extends StatelessWidget {
  final String path;

  const _FileHint(this.path);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceRaised.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Icon(Icons.description_outlined, size: 16, color: colors.textMuted),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              path,
              maxLines: 2,
              style: context.text.labelMedium?.copyWith(
                fontFamily: 'monospace',
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
