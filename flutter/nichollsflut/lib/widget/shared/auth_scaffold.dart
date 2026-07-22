import 'package:flutter/material.dart';

import '../../design/app_theme.dart';
import '../../design/motion/entrance.dart';
import '../../design/tokens/app_motion.dart';
import '../../design/tokens/app_spacing.dart';
import '../../state/theme_state.dart';
import 'app_surface.dart';
import 'content_column.dart';

/// The layout shared by login, register and verify.
///
/// Centring the card is right when it fits, but pinning it to the top is right
/// once the keyboard is up — otherwise the first field ends up under the
/// keyboard. This handles that switch in one place instead of three.
class AuthScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  /// Rendered above the card, e.g. an avatar or an icon.
  final Widget? header;

  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.header,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AppBackdrop(
        imageAsset: themeBackground(context),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
              final keyboardVisible = keyboardHeight > 0;

              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenGutter,
                  vertical: AppSpacing.xl,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - AppSpacing.xxl,
                  ),
                  child: Column(
                    mainAxisAlignment: keyboardVisible
                        ? MainAxisAlignment.start
                        : MainAxisAlignment.center,
                    children: [
                      // The header is decorative; it makes way for the form
                      // rather than pushing it off screen.
                      AnimatedSize(
                        duration: AppMotion.duration(
                          context,
                          AppDuration.medium,
                        ),
                        curve: AppCurves.standard,
                        child: keyboardVisible || header == null
                            ? const SizedBox.shrink()
                            : Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.xl,
                                ),
                                child: header,
                              ),
                      ),
                      ContentColumn(
                        child: AppSurface(
                          raised: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                style: context.text.displaySmall,
                              ).entrance(context, index: 0),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                subtitle,
                                style: context.text.bodyMedium,
                              ).entrance(context, index: 1),
                              const SizedBox(height: AppSpacing.xl),
                              child,
                            ],
                          ),
                        ).surfaceEntrance(context),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// An inline, dismissible error banner shown above a form's submit button.
///
/// Errors belong next to the thing that failed; a banner here is what the user
/// sees without scrolling after a failed submit.
class AuthErrorBanner extends StatelessWidget {
  final String? message;

  const AuthErrorBanner({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AnimatedSize(
      duration: AppMotion.duration(context, AppDuration.fast),
      curve: AppCurves.standard,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: AppSpacing.lg),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.danger.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: colors.danger.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, size: 18, color: colors.danger),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      message!,
                      // Announced by screen readers as soon as it appears.
                      semanticsLabel: message,
                      style: context.text.bodyMedium?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
