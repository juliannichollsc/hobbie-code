import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nichollsflut/il8n/app_localizations.dart';
import 'package:nichollsflut/state/locale_state.dart';

void main() {
  group('AppLocalizations', () {
    test('ships every locale the app claims to support', () {
      final codes = AppLocalizations.supportedLocales
          .map((locale) => locale.languageCode)
          .toSet();

      expect(codes, LocaleState.supportedLanguageCodes.toSet());
    });

    test('resolves the same key in every locale', () {
      const expected = {
        'en': 'Plan your trip',
        'es': 'Planea tu viaje',
        'de': 'Planen Sie Ihre Fahrt',
        'zh': '规划行程',
      };

      for (final entry in expected.entries) {
        final l10n = lookupAppLocalizations(Locale(entry.key));
        expect(l10n.planYourTrip, entry.value, reason: entry.key);
      }
    });
  });

  group('ARB files', () {
    // A key present in the template but missing from a translation silently
    // falls back to English at runtime, which is easy to ship without noticing.
    test('every locale defines exactly the template keys', () {
      final template = _keysOf('en');
      expect(template, isNotEmpty);

      for (final code in LocaleState.supportedLanguageCodes) {
        if (code == 'en') continue;
        expect(
          _keysOf(code),
          template,
          reason: 'app_$code.arb does not match app_en.arb',
        );
      }
    });
  });
}

Set<String> _keysOf(String languageCode) {
  final file = File('lib/il8n/app_$languageCode.arb');
  final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  return json.keys.where((key) => !key.startsWith('@')).toSet();
}
