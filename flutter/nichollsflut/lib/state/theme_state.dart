import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Light/dark preference, persisted across launches.
///
/// Mirrors [LocaleState]: a `ValueNotifier` the root widget listens to, with
/// the stored value loaded once before the first frame so the app never
/// flashes the wrong theme on startup.
class ThemeState {
  static const String _key = 'theme.is_dark';

  /// Backdrop photographs, one per theme.
  static const String darkBackground = 'assets/resources/imgs/background_1.jpg';
  static const String lightBackground = 'assets/resources/imgs/background_2.png';

  static final ValueNotifier<bool> notifier = ValueNotifier<bool>(true);

  static SharedPreferences? _prefs;

  static bool get isDark => notifier.value;

  /// Reads the stored preference. Must be awaited before `runApp`.
  static Future<void> ensureLoaded([SharedPreferences? prefs]) async {
    _prefs = prefs ?? await SharedPreferences.getInstance();
    notifier.value = _prefs!.getBool(_key) ?? true;
  }

  static Future<void> setDark(bool value) async {
    if (notifier.value == value) return;
    notifier.value = value;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool(_key, value);
  }

  static Future<void> toggle() => setDark(!notifier.value);
}

/// The backdrop image matching the current theme.
String themeBackground(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? ThemeState.darkBackground
      : ThemeState.lightBackground;
}
