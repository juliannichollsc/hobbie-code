import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../design/app_theme.dart';
import '../../design/motion/entrance.dart';
import '../../design/tokens/app_spacing.dart';
import '../../il8n/app_localizations.dart';
import '../../state/locale_state.dart';
import '../../state/theme_state.dart';
import '../../widget/shared/app_sheet.dart';
import '../../widget/shared/app_surface.dart';
import '../../widget/shared/content_column.dart';
import '../../widget/shared/lightdark.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const String _linkedInUrl = 'https://www.linkedin.com/in/jnichollsc/';
  static const String _contactEmail = 'jnichollsc7@gmail.com';
  static const String _contactSubject = 'Propuesta trabajo / Job proposal';

  bool _pushNotificationsEnabled = true;

  /// Language names are written in their own language, which is how a user who
  /// cannot read the current one finds their way back.
  static const Map<String, String> _languageNames = {
    'en': 'English',
    'es': 'Español',
    'de': 'Deutsch',
    'zh': '中文',
  };

  Future<void> _showLanguageSelector() async {
    final currentCode = Localizations.localeOf(context).languageCode;

    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) => AppSheet(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: RadioGroup<String>(
          groupValue: currentCode,
          // The selection is written to preferences immediately, so the choice
          // survives a restart without a separate save step.
          onChanged: (code) {
            if (code == null) return;
            LocaleState.setLocale(Locale(code));
            Navigator.of(sheetContext).pop();
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: staggered(
              sheetContext,
              _languageNames.entries
                  .map(
                    (entry) => RadioListTile<String>(
                      title: Text(entry.value),
                      value: entry.key,
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ),
    );
  }

  void _onPushNotificationsChanged(bool value) {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _pushNotificationsEnabled = value);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(
          value ? l10n.notificationsEnabled : l10n.notificationsDisabled,
        ),
      ),
    );
  }

  Future<bool> _launch(Uri uri, {LaunchMode? mode}) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: mode ?? LaunchMode.platformDefault,
      );
      if (!launched && mounted) _showLinkError();
      return launched;
    } catch (_) {
      if (mounted) _showLinkError();
      return false;
    }
  }

  void _showLinkError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.couldNotOpenLink)),
    );
  }

  Future<void> _openContactEmail() async {
    // The web compose URL works everywhere; the app scheme is tried first on
    // Android because it lands in the user's installed client.
    final webUri = Uri.https('mail.google.com', '/mail/', {
      'view': 'cm',
      'fs': '1',
      'to': _contactEmail,
      'su': _contactSubject,
    });

    if (Theme.of(context).platform == TargetPlatform.android) {
      final appUri = Uri(
        scheme: 'googlegmail',
        host: 'co',
        queryParameters: {'to': _contactEmail, 'subject': _contactSubject},
      );
      if (await _launch(appUri, mode: LaunchMode.externalApplication)) return;
    }

    await _launch(webUri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: staggered(context, [
          AppSectionLabel(l10n.appearance),
          AppSurface(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: ValueListenableBuilder<bool>(
              valueListenable: ThemeState.notifier,
              builder: (context, isDark, _) => ListTile(
                leading: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
                title: Text(l10n.darkMode),
                subtitle: Text(isDark ? l10n.on : l10n.off),
                trailing: const LightDarkWidget(),
              ),
            ),
          ),

          AppSectionLabel(l10n.notifications),
          AppSurface(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: Text(l10n.pushNotifications),
                  subtitle: Text(l10n.receiveAppAlerts),
                  trailing: Switch(
                    value: _pushNotificationsEnabled,
                    onChanged: _onPushNotificationsChanged,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: Text(l10n.emailUpdates),
                  subtitle: Text(l10n.newsAndTips),
                  trailing: Icon(
                    Icons.open_in_new,
                    size: 18,
                    color: colors.textMuted,
                  ),
                  onTap: _openContactEmail,
                ),
              ],
            ),
          ),

          AppSectionLabel(l10n.general),
          AppSurface(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(l10n.language),
                  subtitle: Text(
                    _languageNames[Localizations.localeOf(context)
                            .languageCode] ??
                        _languageNames['en']!,
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: colors.textMuted,
                  ),
                  onTap: _showLanguageSelector,
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.about),
                  subtitle: Text(l10n.aboutVersion),
                ),
              ],
            ),
          ),

          AppSectionLabel(l10n.connect),
          AppSurface(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: ListTile(
              leading: const Icon(Icons.link),
              title: Text(l10n.linkedIn),
              subtitle: Text(l10n.julianNichollsC),
              trailing: Icon(
                Icons.open_in_new,
                size: 18,
                color: colors.textMuted,
              ),
              onTap: () => _launch(Uri.parse(_linkedInUrl)),
            ),
          ),
        ]),
        ),
      ),
    );
  }
}
