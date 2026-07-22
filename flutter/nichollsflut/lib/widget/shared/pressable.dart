import 'package:flutter/material.dart';

import '../../design/tokens/app_motion.dart';
import '../../design/tokens/app_spacing.dart';

/// A tap target that answers immediately.
///
/// Pressing scales the child down slightly and fades it; releasing springs it
/// back. The scale is applied with a transform, so surrounding content never
/// reflows, and the whole effect is skipped under reduced motion — the tap
/// itself always works.
class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Announced by screen readers. Required whenever the child is icon-only.
  final String? semanticLabel;

  /// How far the child shrinks while held.
  final double pressedScale;

  /// Expands the hit area to at least [AppTouch.minTarget] on both axes.
  final bool enforceMinTarget;

  final BorderRadius? borderRadius;

  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.pressedScale = 0.96,
    this.enforceMinTarget = true,
    this.borderRadius,
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  bool get _enabled => widget.onTap != null || widget.onLongPress != null;

  void _setPressed(bool value) {
    if (!_enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    final scale = _pressed && !reduced ? widget.pressedScale : 1.0;

    Widget content = AnimatedScale(
      scale: scale,
      duration: AppMotion.duration(context, AppDuration.instant),
      curve: AppCurves.enter,
      child: AnimatedOpacity(
        opacity: _pressed ? 0.85 : 1,
        duration: AppMotion.duration(context, AppDuration.instant),
        child: widget.child,
      ),
    );

    if (widget.enforceMinTarget) {
      content = ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppTouch.minTarget,
          minHeight: AppTouch.minTarget,
        ),
        child: Center(widthFactor: 1, heightFactor: 1, child: content),
      );
    }

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        child: content,
      ),
    );
  }
}
