import 'dart:convert';
import 'dart:io';

import 'package:alacena/l10n/locale_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('all ARB locales have the same non-empty keys and placeholders', () {
    final files = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.arb'))
        .toList();
    expect(files, hasLength(22));
    final arbLocales = files
        .map((file) => RegExp(r'app_(.+)\.arb$').firstMatch(file.path)![1]!)
        .toSet();
    expect(arbLocales, supportedLanguageCodes.toSet());

    Map<String, Object?> decode(File file) =>
        jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    final template = decode(File('lib/l10n/app_es.arb'));
    final english = decode(File('lib/l10n/app_en.arb'));
    final templateKeys = _translationKeys(template);
    const newUiKeys = {
      'backupFrequency',
      'backupNever',
      'backupDaily',
      'backupWeekly',
      'backupMonthly',
      'backupEveryThreeMonths',
      'backupEveryNDays',
      'backupCustomDays',
      'backupLast',
      'backupNext',
      'backupCustomRange',
      'dishDescriptionTitle',
      'dishIngredientsTitle',
      'dishRecipeTitle',
      'retry',
      'inputNameRequired',
      'inputNameMin',
      'inputNameMax',
      'inputNameNeedsLetter',
      'inputQuantityRequired',
      'inputQuantityInvalid',
      'inputQuantityPositive',
      'inputQuantityMax',
      'inputQuantityPrecision',
      'inputUnitRequired',
      'inputUnitUnsupported',
      'inputDateTooFar',
      'inputExpiredWarning',
      'inputIntegerRange',
      'inputPhotoUnsupported',
      'inputPhotoTooLarge',
      'inputPhotoUnreadable',
      'inputReviewFields',
      'duplicateTitle',
      'duplicateSum',
      'duplicateSeparate',
      'openSettings',
      'inputPhotoPermission',
      'noteOptional',
      'noteSemanticLabel',
      'noteTooLong',
      'editItem',
      'shareShoppingList',
      'quickAddWithNote',
      'addNote',
      'close',
      'edit',
      'expirationLabel',
    };
    final placeholderPattern = RegExp(r'\{([A-Za-z][A-Za-z0-9_]*)\}');
    final groupedPlaceholderPattern = RegExp(r'\[%([A-Za-z][A-Za-z0-9_]*)%\]');
    const groupedResourceLines = {
      'backupCopy': 28,
      'soundCopy': 4,
      'infoCopy': 13,
      'aboutAlacenaCopy': 10,
      'aboutInnovatechCopy': 12,
      'innovatechLinkLabels': 5,
      'faqCopy': 10,
      'privacyCopy': 10,
      'termsCopy': 10,
      'aiDisclosureCopy': 2,
    };

    for (final file in files) {
      final arb = decode(file);
      expect(arb['@@locale'], isA<String>(), reason: file.path);
      expect(
        arb['@@locale'],
        RegExp(r'app_(.+)\.arb$').firstMatch(file.path)![1],
        reason: file.path,
      );
      expect(_translationKeys(arb), templateKeys, reason: file.path);
      if (arb['@@locale'] != 'en') {
        for (final key in newUiKeys) {
          expect(
            arb[key],
            isNot(english[key]),
            reason: '${file.path}: untranslated $key',
          );
        }
      }

      for (final key in templateKeys) {
        final value = arb[key];
        expect(value, isA<String>(), reason: '${file.path}: $key');
        expect(
          (value as String).trim(),
          isNotEmpty,
          reason: '${file.path}: $key',
        );
        expect(
          placeholderPattern.allMatches(value).map((match) => match[1]).toSet(),
          placeholderPattern
              .allMatches(template[key]! as String)
              .map((match) => match[1])
              .toSet(),
          reason: '${file.path}: $key placeholders',
        );
      }

      for (final entry in groupedResourceLines.entries) {
        final lines = (arb[entry.key]! as String).split('\n');
        expect(
          lines,
          hasLength(entry.value),
          reason: '${file.path}: ${entry.key} line count',
        );
        expect(
          lines.every((line) => line.trim().isNotEmpty),
          isTrue,
          reason: '${file.path}: ${entry.key} empty line',
        );
        final templateLines = (template[entry.key]! as String).split('\n');
        for (var index = 0; index < lines.length; index++) {
          expect(
            groupedPlaceholderPattern
                .allMatches(lines[index])
                .map((match) => match[1])
                .toSet(),
            groupedPlaceholderPattern
                .allMatches(templateLines[index])
                .map((match) => match[1])
                .toSet(),
            reason: '${file.path}: ${entry.key} line $index placeholders',
          );
        }
        if (arb['@@locale'] != 'es' && arb['@@locale'] != 'en') {
          expect(
            arb[entry.key],
            isNot(english[entry.key]),
            reason: '${file.path}: ${entry.key} should be translated',
          );
        }
      }
    }
  });
}

Set<String> _translationKeys(Map<String, Object?> arb) =>
    arb.keys.where((key) => key != '@@locale' && !key.startsWith('@')).toSet();
