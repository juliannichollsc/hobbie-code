import 'package:flutter/material.dart';

import '../../core/errors/error_messages.dart';
import '../../design/app_theme.dart';
import '../../design/motion/entrance.dart';
import '../../design/tokens/app_motion.dart';
import '../../design/tokens/app_spacing.dart';
import '../../domain/navigation/geo.dart';
import '../../domain/navigation/navigation_state.dart';
import '../../il8n/app_localizations.dart';
import '../shared/app_surface.dart';
import '../shared/pressable.dart';

/// The card that reports and controls the trip.
///
/// It swaps between four shapes — nothing planned, planning, route ready and
/// trip running — and animates its own height between them, so the map is never
/// covered by more panel than the current state needs.
class TripPanel extends StatelessWidget {
  final NavigationState state;
  final VoidCallback onPlan;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onRestart;
  final VoidCallback onClear;

  const TripPanel({
    super.key,
    required this.state,
    required this.onPlan,
    required this.onStart,
    required this.onPause,
    required this.onRestart,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AppMotion.duration(context, AppDuration.medium),
      curve: AppCurves.standard,
      alignment: Alignment.bottomCenter,
      child: AnimatedSwitcher(
        duration: AppMotion.duration(context, AppDuration.medium),
        switchInCurve: AppCurves.enter,
        switchOutCurve: AppCurves.exit,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.12),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: AppSurface(
          // Keying on the status is what tells AnimatedSwitcher that the panel
          // became a different thing rather than merely re-rendering.
          key: ValueKey<RouteStatus>(state.status),
          raised: true,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: _content(context),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return switch (state.status) {
      RouteStatus.idle => _IdleContent(onPlan: onPlan),
      RouteStatus.planning => _PlanningContent(message: l10n.computingRoute),
      RouteStatus.failed => _FailedContent(
          message: ErrorMessages.forRouteKey(
            l10n,
            state.errorKey ?? 'routePlanningFailed',
          ),
          onRetry: onPlan,
        ),
      RouteStatus.ready ||
      RouteStatus.navigating ||
      RouteStatus.paused ||
      RouteStatus.arrived =>
        _TripContent(
          state: state,
          onStart: onStart,
          onPause: onPause,
          onRestart: onRestart,
          onClear: onClear,
          onEdit: onPlan,
        ),
    };
  }
}

class _IdleContent extends StatelessWidget {
  final VoidCallback onPlan;

  const _IdleContent({required this.onPlan});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Pressable(
      onTap: onPlan,
      enforceMinTarget: false,
      semanticLabel: l10n.planYourTrip,
      child: Row(
        children: [
          Icon(Icons.search, color: colors.textMuted),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              l10n.planYourTrip,
              style: context.text.bodyLarge?.copyWith(color: colors.textMuted),
            ),
          ),
          Icon(Icons.route, color: colors.accent),
        ],
      ),
    );
  }
}

class _PlanningContent extends StatelessWidget {
  final String message;

  const _PlanningContent({required this.message});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(strokeWidth: 2.4),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(child: Text(message, style: context.text.bodyLarge)),
      ],
    );
  }
}

class _FailedContent extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _FailedContent({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Row(
      children: [
        Icon(Icons.error_outline, color: colors.danger),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            message,
            style: context.text.bodyMedium?.copyWith(color: colors.textPrimary),
          ),
        ),
        TextButton(onPressed: onRetry, child: Text(l10n.retry)),
      ],
    );
  }
}

class _TripContent extends StatelessWidget {
  final NavigationState state;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onRestart;
  final VoidCallback onClear;
  final VoidCallback onEdit;

  const _TripContent({
    required this.state,
    required this.onStart,
    required this.onPause,
    required this.onRestart,
    required this.onClear,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final arrived = state.status == RouteStatus.arrived;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _StatusDot(status: state.status),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(_statusLabel(l10n), style: context.text.titleSmall),
            ),
            Pressable(
              onTap: onClear,
              semanticLabel: l10n.clearRoute,
              child: Icon(Icons.close, size: 20, color: colors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),

        _RouteEndpoints(state: state, onEdit: onEdit),
        const SizedBox(height: AppSpacing.lg),

        // A progress bar makes "how far along am I" answerable without reading
        // the numbers underneath it.
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: state.progress),
            duration: AppMotion.duration(context, AppDuration.instant),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 6,
              backgroundColor: colors.border,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        Row(
          children: [
            Expanded(
              child: _Metric(
                label: l10n.remainingLabel,
                value: Geo.formatDistance(state.remainingMeters),
              ),
            ),
            Expanded(
              child: _Metric(
                label: l10n.etaLabel,
                value: Geo.formatDuration(state.remainingDuration),
              ),
            ),
            Expanded(
              child: _Metric(
                label: l10n.stopsLabel,
                value: '${state.path?.points.length ?? 0}',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        Row(
          children: [
            if (state.progress > 0)
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.md),
                child: OutlinedButton(
                  onPressed: onRestart,
                  child: Icon(Icons.replay, size: 20, color: colors.textPrimary),
                ),
              ),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: state.isMoving ? onPause : onStart,
                icon: Icon(
                  state.isMoving
                      ? Icons.pause
                      : (arrived ? Icons.replay : Icons.navigation),
                  size: 20,
                ),
                label: Text(_actionLabel(l10n)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _statusLabel(AppLocalizations l10n) => switch (state.status) {
        RouteStatus.navigating => l10n.tripNavigating,
        RouteStatus.paused => l10n.tripPaused,
        RouteStatus.arrived => l10n.tripArrived,
        _ => l10n.tripReady,
      };

  String _actionLabel(AppLocalizations l10n) => switch (state.status) {
        RouteStatus.navigating => l10n.pauseTrip,
        RouteStatus.paused => l10n.resumeTrip,
        RouteStatus.arrived => l10n.restartTrip,
        _ => l10n.startTrip,
      };
}

/// A dot that pulses only while the trip is actually advancing, so motion on
/// screen always means motion on the map.
class _StatusDot extends StatelessWidget {
  final RouteStatus status;

  const _StatusDot({required this.status});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = switch (status) {
      RouteStatus.navigating => colors.accent,
      RouteStatus.arrived => colors.success,
      RouteStatus.paused => colors.textMuted,
      _ => colors.textSecondary,
    };

    final dot = Container(
      height: 8,
      width: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );

    if (status != RouteStatus.navigating || context.reducedMotion) return dot;
    return dot.pulse(context);
  }
}

class _RouteEndpoints extends StatelessWidget {
  final NavigationState state;
  final VoidCallback onEdit;

  const _RouteEndpoints({required this.state, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Pressable(
      onTap: onEdit,
      enforceMinTarget: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                height: 10,
                width: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.accent, width: 2),
                ),
              ),
              Container(
                height: 18,
                width: 2,
                color: colors.border,
              ),
              Icon(Icons.place, size: 14, color: colors.danger),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.origin?.name ?? '—',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  state.destination?.name ?? '—',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium,
                ),
              ],
            ),
          ),
          Icon(Icons.edit_outlined, size: 18, color: colors.textMuted),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;

  const _Metric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: context.text.labelSmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: context.text.titleMedium?.copyWith(
            // Tabular figures stop the row from twitching as the numbers count
            // down during playback.
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
