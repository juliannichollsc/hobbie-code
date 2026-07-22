import 'package:flutter/material.dart';

import '../../core/errors/error_messages.dart';
import '../../design/app_theme.dart';
import '../../design/motion/entrance.dart';
import '../../design/tokens/app_motion.dart';
import '../../design/tokens/app_spacing.dart';
import '../../domain/auth/auth_models.dart';
import '../../il8n/app_localizations.dart';
import '../../main.dart';
import '../../widget/shared/app_form.dart';
import '../../widget/shared/app_surface.dart';
import '../../widget/shared/avatarpicker.dart';
import '../../widget/shared/content_column.dart';

/// The signed-in user's details.
///
/// The profile is loaded through the repository rather than hardcoded, so the
/// screen already renders whatever a backend returns — and meanwhile shows the
/// same loading and error states it will need then.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<UserProfile> _profile;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _profile = AppServices.of(context).authRepository.currentUser();
  }

  void _reload() {
    setState(() {
      _profile = AppServices.of(context).authRepository.currentUser();
    });
  }

  Future<void> _logOut() async {
    await AppServices.of(context).authRepository.logOut();
    // Dropping the session makes the router redirect to login on its own.
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenGutter,
        AppSpacing.lg,
        AppSpacing.screenGutter,
        // Clears the floating bottom bar.
        120,
      ),
      child: ContentColumn(
        child: Column(
        children: [
          const AvatarPicker(radius: 60).surfaceEntrance(context),
          const SizedBox(height: AppSpacing.xl),

          FutureBuilder<UserProfile>(
            future: _profile,
            builder: (context, snapshot) {
              return AnimatedSize(
                duration: AppMotion.duration(context, AppDuration.medium),
                curve: AppCurves.standard,
                child: switch (snapshot.connectionState) {
                  ConnectionState.waiting => const _ProfileSkeleton(),
                  _ => snapshot.hasError
                      ? _ProfileError(
                          message: ErrorMessages.forException(
                            l10n,
                            snapshot.error!,
                          ),
                          onRetry: _reload,
                        )
                      : _ProfileDetails(profile: snapshot.data!),
                },
              );
            },
          ),

          const SizedBox(height: AppSpacing.xl),
          AppSurface(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: ListTile(
              leading: Icon(Icons.logout, color: context.colors.danger),
              title: Text(
                l10n.logOut,
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.danger,
                ),
              ),
              onTap: _logOut,
            ),
          ).entrance(context, index: 4),
        ],
        ),
      ),
    );
  }
}

class _ProfileDetails extends StatelessWidget {
  final UserProfile profile;

  const _ProfileDetails({required this.profile});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppSurface(
      raised: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            profile.fullName,
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ).entrance(context, index: 0),
          const SizedBox(height: AppSpacing.xl),
          ...staggered(context, [
            _ProfileRow(
              icon: Icons.email_outlined,
              label: l10n.email,
              value: profile.email,
            ),
            const Divider(height: AppSpacing.xxl),
            _ProfileRow(
              icon: Icons.phone_outlined,
              label: l10n.phone,
              value: profile.phone,
            ),
          ], startIndex: 1),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: context.colors.textMuted),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(), style: context.text.labelSmall),
              const SizedBox(height: 2),
              Text(value, style: context.text.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}

/// Placeholder blocks matching the real layout, so the card does not resize
/// when the data lands.
class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      raised: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SkeletonBar(width: 160, height: 24),
          const SizedBox(height: AppSpacing.xl),
          const _SkeletonBar(width: 90, height: 12),
          const SizedBox(height: AppSpacing.sm),
          const _SkeletonBar(width: 220, height: 16),
          const SizedBox(height: AppSpacing.xxl),
          const _SkeletonBar(width: 90, height: 12),
          const SizedBox(height: AppSpacing.sm),
          const _SkeletonBar(width: 180, height: 16),
        ],
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  final double width;
  final double height;

  const _SkeletonBar({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final bar = Center(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: context.colors.border,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
      ),
    );

    // The shimmer is what distinguishes "still loading" from "empty"; without
    // motion the placeholder reads as content.
    if (context.reducedMotion) return bar;
    return bar.pulse(context);
  }
}

class _ProfileError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ProfileError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppSurface(
      raised: true,
      child: Column(
        children: [
          Icon(Icons.cloud_off, size: 40, color: context.colors.textMuted),
          const SizedBox(height: AppSpacing.lg),
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.text.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppPrimaryButton(label: l10n.retry, onPressed: onRetry),
        ],
      ),
    );
  }
}
