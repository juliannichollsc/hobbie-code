import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _localeKey = 'locale';

class LocaleState {
  static const List<String> supportedLanguageCodes = ['en', 'es', 'de', 'zh'];
  static final ValueNotifier<Locale> notifier =
      ValueNotifier<Locale>(const Locale('en'));
  static SharedPreferences? _prefs;

  static Future<void> ensureLoaded([SharedPreferences? prefs]) async {
    _prefs ??= prefs ?? await SharedPreferences.getInstance();
    final code = _prefs!.getString(_localeKey) ?? 'en';
    final resolvedCode =
        supportedLanguageCodes.contains(code) ? code : supportedLanguageCodes[0];
    notifier.value = Locale(resolvedCode);
  }

  static Future<void> setLocale(Locale locale) async {
    final code = supportedLanguageCodes.contains(locale.languageCode)
        ? locale.languageCode
        : supportedLanguageCodes[0];
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(_localeKey, code);
    notifier.value = Locale(code);
  }

  static void toggle() {
    final currentCode = notifier.value.languageCode;
    final currentIndex = supportedLanguageCodes.indexOf(currentCode);
    final nextIndex =
        currentIndex == -1 ? 0 : (currentIndex + 1) % supportedLanguageCodes.length;
    setLocale(Locale(supportedLanguageCodes[nextIndex]));
  }
}
