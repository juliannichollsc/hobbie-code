import 'package:flutter/material.dart';

import '../../design/tokens/app_spacing.dart';
import 'app_surface.dart';
import 'content_column.dart';

/// The shell every modal bottom sheet in the app uses.
///
/// Sheets float as cards with a margin on all sides instead of sitting flush
/// against the screen edges. Two reasons: the rounded corners only read as
/// corners when there is background behind them, and it matches the floating
/// navigation bar the sheet appears over.
///
/// The bottom margin also absorbs the keyboard inset, so a focused field never
/// ends up behind the keyboard.
class AppSheet extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const AppSheet({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        // With the keyboard down the sheet clears the floating navigation bar
        // it sits above; with the keyboard up that gap is wasted height, so it
        // shrinks to a plain margin.
        keyboardInset > 0
            ? keyboardInset + AppSpacing.lg
            : AppSpacing.xxl + AppSpacing.lg,
      ),
      child: ContentColumn(
        child: AppSurface(
          raised: true,
          radius: AppRadius.xl,
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// The grab handle at the top of a sheet.
class AppSheetHandle extends StatelessWidget {
  const AppSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        height: 4,
        width: 40,
        margin: const EdgeInsets.only(bottom: AppSpacing.lg),
        decoration: BoxDecoration(
          color: Theme.of(context).dividerColor,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      ),
    );
  }
}
