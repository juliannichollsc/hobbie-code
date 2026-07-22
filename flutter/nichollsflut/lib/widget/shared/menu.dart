import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../design/app_theme.dart';
import '../../design/motion/entrance.dart';
import '../../design/tokens/app_spacing.dart';
import '../../il8n/app_localizations.dart';
import '../../main.dart';
import '../../routes/route.dart';
import '../../state/theme_state.dart';
import 'app_surface.dart';
import 'lightdark.dart';

/// Secondary navigation.
///
/// The drawer holds destinations that do not deserve a permanent tab, plus the
/// theme switch. Signing out sits at the bottom, separated from everything
/// else, so it is never hit by accident.
class MenuWidget extends StatelessWidget {
  const MenuWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Drawer(
      child: AppBackdrop(
        imageAsset: themeBackground(context),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Row(
                  children: [
                    Icon(Icons.explore, color: colors.accent, size: 28),
                    const SizedBox(width: AppSpacing.md),
                    Text(l10n.menu, style: context.text.headlineSmall),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: staggered(context, [
                    _MenuItem(
                      icon: Icons.map_outlined,
                      label: l10n.home,
                      onTap: () => _go(context, AppRoutes.home),
                    ),
                    _MenuItem(
                      icon: Icons.person_outline,
                      label: l10n.profile,
                      onTap: () => _go(context, AppRoutes.profile),
                    ),
                    _MenuItem(
                      icon: Icons.settings_outlined,
                      label: l10n.settings,
                      onTap: () => _go(context, AppRoutes.settings),
                    ),
                    const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
                    ListTile(
                      leading: Icon(
                        Icons.brightness_6_outlined,
                        color: colors.textSecondary,
                      ),
                      title: Text(l10n.darkMode),
                      trailing: const LightDarkWidget(),
                    ),
                  ]),
                ),
              ),

              const Divider(height: 1),
              _MenuItem(
                icon: Icons.logout,
                label: l10n.logOut,
                danger: true,
                onTap: () async {
                  final navigator = Navigator.of(context);
                  final services = AppServices.of(context);
                  navigator.pop();
                  await services.authRepository.logOut();
                },
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }

  /// Closing the drawer before navigating keeps the transition from playing
  /// behind a panel that is still sliding away.
  static void _go(BuildContext context, String location) {
    Navigator.of(context).pop();
    context.go(location);
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = danger ? colors.danger : colors.textPrimary;

    return ListTile(
      leading: Icon(icon, color: danger ? colors.danger : colors.textSecondary),
      title: Text(label, style: context.text.bodyLarge?.copyWith(color: color)),
      onTap: onTap,
    );
  }
}
