import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../design/app_theme.dart';
import '../../design/tokens/app_motion.dart';
import '../../design/tokens/app_spacing.dart';
import '../../il8n/app_localizations.dart';
import '../../state/theme_state.dart';
import 'app_surface.dart';
import 'menu.dart';
import 'pressable.dart';

/// Chrome shared by the three signed-in tabs.
///
/// The shell owns the backdrop, app bar and bottom navigation; each branch only
/// renders its own content. Because it wraps a [StatefulNavigationShell],
/// switching tabs keeps every branch's state alive rather than rebuilding it.
class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final index = navigationShell.currentIndex;

    // Two labels per destination: the full one titles the screen, the short one
    // rides in the navigation bar. A tab gets roughly a third of the width, and
    // translations vary wildly in length — "Settings" is 8 characters,
    // "Configuración" is 13 — so the bar needs its own wording rather than
    // ellipsising whatever the title happens to be.
    final destinations = <_ShellDestination>[
      _ShellDestination(
        icon: Icons.map_outlined,
        selectedIcon: Icons.map,
        title: l10n.home,
        shortLabel: l10n.navHome,
      ),
      _ShellDestination(
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
        title: l10n.profile,
        shortLabel: l10n.navProfile,
      ),
      _ShellDestination(
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings,
        title: l10n.settings,
        shortLabel: l10n.navSettings,
      ),
    ];

    return Scaffold(
      extendBody: true,
      drawer: const MenuWidget(),
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            onPressed: Scaffold.of(context).openDrawer,
            icon: const Icon(Icons.menu),
            tooltip: l10n.openMenu,
          ),
        ),
        // Crossfading the title makes a tab switch read as one movement
        // instead of the label snapping ahead of the content.
        title: AnimatedSwitcher(
          duration: AppMotion.duration(context, AppDuration.fast),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.25),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: Text(
            destinations[index].title,
            key: ValueKey<int>(index),
          ),
        ),
      ),
      body: AppBackdrop(
        imageAsset: themeBackground(context),
        child: SafeArea(bottom: false, child: navigationShell),
      ),
      bottomNavigationBar: _ShellNavigationBar(
        destinations: destinations,
        currentIndex: index,
        onSelect: _goToBranch,
      ),
    );
  }

  /// Tapping the tab you are already on pops that branch back to its root,
  /// which is the behaviour both platforms' guidelines expect.
  void _goToBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}

class _ShellDestination {
  final IconData icon;
  final IconData selectedIcon;

  /// Full name, used for the app bar and for screen readers.
  final String title;

  /// Compact name for the navigation bar.
  final String shortLabel;

  const _ShellDestination({
    required this.icon,
    required this.selectedIcon,
    required this.title,
    required this.shortLabel,
  });
}

/// A floating bottom bar that reads over the map.
///
/// The active destination is marked by a pill that grows in place and reveals
/// its label, so the current location is obvious without relying on colour
/// alone.
class _ShellNavigationBar extends StatelessWidget {
  final List<_ShellDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  const _ShellNavigationBar({
    required this.destinations,
    required this.currentIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenGutter,
          0,
          AppSpacing.screenGutter,
          AppSpacing.md,
        ),
        child: AppSurface(
          raised: true,
          radius: AppRadius.full,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: List<Widget>.generate(destinations.length, (index) {
              final destination = destinations[index];
              final selected = index == currentIndex;

              return Expanded(
                child: Semantics(
                  selected: selected,
                  child: Pressable(
                    onTap: () => onSelect(index),
                    // Screen readers get the full name even though the visible
                    // label is abbreviated.
                    semanticLabel: destination.title,
                    enforceMinTarget: false,
                    child: AnimatedContainer(
                      duration: AppMotion.duration(context, AppDuration.medium),
                      curve: AppCurves.standard,
                      height: AppTouch.minTarget,
                      decoration: BoxDecoration(
                        color: selected
                            ? colors.accent.withValues(alpha: 0.16)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            selected
                                ? destination.selectedIcon
                                : destination.icon,
                            size: 22,
                            color: selected ? colors.accent : colors.textMuted,
                          ),
                          // The label appears only for the active tab: it keeps
                          // the bar compact while still naming where the user
                          // is.
                          //
                          // Flexible, because a translated label can be much
                          // longer than the English one — "Configuración" and
                          // "Startseite" both overflow a third of a phone's
                          // width. This lets the text shrink and ellipsise
                          // instead of pushing past the pill.
                          Flexible(
                            child: ClipRect(
                            child: AnimatedAlign(
                              duration: AppMotion.duration(
                                context,
                                AppDuration.medium,
                              ),
                              curve: AppCurves.standard,
                              alignment: Alignment.centerLeft,
                              widthFactor: selected ? 1 : 0,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  left: AppSpacing.sm,
                                  right: AppSpacing.xs,
                                ),
                                child: Text(
                                  destination.shortLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  softWrap: false,
                                  style: context.text.titleSmall?.copyWith(
                                    color: colors.accent,
                                  ),
                                ),
                              ),
                            ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
