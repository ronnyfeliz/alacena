import 'package:alacena/l10n/locale_utils.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

void main() {
  group('languageCodeFromLocale', () {
    test('maps Norwegian and Chinese script/region aliases', () {
      expect(languageCodeFromLocale(const Locale('no', 'NO')), 'nb');
      expect(
        languageCodeFromLocale(
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        ),
        'zh_TW',
      );
      expect(languageCodeFromLocale(const Locale('zh', 'TW')), 'zh_TW');
      expect(languageCodeFromLocale(const Locale('zh', 'CN')), 'zh');
    });

    test('falls back to Spanish for unsupported system locales', () {
      expect(languageCodeFromLocale(const Locale('es', 'MX')), 'es');
      expect(languageCodeFromLocale(const Locale('tr', 'TR')), 'es');
    });
  });

  group('preferredLanguageCode', () {
    test('uses the detected system language when no choice is stored', () {
      expect(
        preferredLanguageCode(
          storedCode: null,
          systemLocale: const Locale('fr', 'CA'),
        ),
        'fr',
      );
    });

    test('preserves supported saved selections and normalizes old aliases', () {
      expect(
        preferredLanguageCode(
          storedCode: 'zh-Hant-TW',
          systemLocale: const Locale('en'),
        ),
        'zh_TW',
      );
      expect(
        preferredLanguageCode(
          storedCode: 'no_NO',
          systemLocale: const Locale('en'),
        ),
        'nb',
      );
    });

    test('uses Spanish for an unsupported saved language', () {
      expect(
        preferredLanguageCode(
          storedCode: 'tr',
          systemLocale: const Locale('fr'),
        ),
        'es',
      );
    });
  });

  test('creates a Traditional Chinese locale with a country code', () {
    expect(localeFromCode('zh_TW'), const Locale('zh', 'TW'));
    expect(localeFromCode('fr'), const Locale('fr'));
  });

  test('formats dates for all supported locales', () async {
    await initializeDateFormatting();
    for (final code in supportedLanguageCodes) {
      expect(
        DateFormat.yMd(code).format(DateTime(2026, 6, 14)),
        isNotEmpty,
        reason: code,
      );
      expect(
        NumberFormat.decimalPattern(code).format(12345.6),
        isNotEmpty,
        reason: code,
      );
    }
  });
}
