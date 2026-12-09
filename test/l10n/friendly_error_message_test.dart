import 'package:alacena/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('internal error codes are hidden in all supported locales', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final strings = await AppLocalizations.delegate.load(locale);
      final message = strings.loadingFailed('ALA-UI-001');
      expect(message, isNot(contains('ALA-UI-001')), reason: '$locale');
      expect(message, isNot(contains('ALA-')), reason: '$locale');
      expect(message.trim(), isNotEmpty, reason: '$locale');
    }
  });
}
