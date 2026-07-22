import 'package:flutter/material.dart';

import '../../design/tokens/app_spacing.dart';

/// Centres a column of content and caps how wide it can grow.
///
/// Used by every scrollable screen so they all respond to the viewport the same
/// way. Without it, auth screens stayed narrow while profile and settings
/// stretched edge to edge on a desktop browser, which read as two different
/// apps.
class ContentColumn extends StatelessWidget {
  final Widget child;

  const ContentColumn({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppSpacing.contentMaxWidth,
        ),
        child: child,
      ),
    );
  }
}
