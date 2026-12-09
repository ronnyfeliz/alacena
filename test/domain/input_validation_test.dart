import 'package:characters/characters.dart';
import 'package:alacena/domain/validation/input_validation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validateName', () {
    test('requires a Unicode name with at least two graphemes', () {
      expect(validateName('  ').code, InputValidationCode.nameRequired);
      expect(validateName('A').code, InputValidationCode.nameTooShort);
      expect(validateName('😀😀').code, InputValidationCode.nameNeedsLetter);
      expect(validateName('7Up').isValid, isTrue);
      expect(validateName('食べ物').isValid, isTrue);
      expect(validateName('عسل').isValid, isTrue);
      expect(validateName('ไก่').isValid, isTrue);
    });

    test('normalizes whitespace and removes invisible direction controls', () {
      expect(sanitizeName('  azúcar\u200B  morena  '), 'azúcar morena');
      expect(sanitizeName('  arroz\ncon\tpollo  '), 'arroz con pollo');
      expect(validateName('a\u202Eb').isValid, isTrue);
    });

    test('counts grapheme clusters and enforces the upper boundary', () {
      expect(validateName('a\u0301').code, InputValidationCode.nameTooShort);
      expect(validateName('a' * 60).isValid, isTrue);
      expect(validateName('a' * 61).code, InputValidationCode.nameTooLong);
    });
  });

  group('validateQuantity', () {
    test('accepts localized separators and Unicode decimal digits', () {
      expect(validateQuantity('2,5', unit: 'kg').numberValue, 2.5);
      expect(validateQuantity('٢٫٥', unit: 'kg').code, isNull);
      expect(validateQuantity('٢,٥', unit: 'kg').numberValue, 2.5);
      expect(validateQuantity('２.５', unit: 'kg').numberValue, 2.5);
    });

    group('validateNote', () {
      test('allows empty input and normalizes whitespace and controls', () {
        expect(normalizeNote(null), isNull);
        expect(normalizeNote('   \n\t  '), isNull);
        expect(
          normalizeNote('  arroz\u200B\ncon\tpollo  '),
          'arroz\ncon pollo',
        );
        expect(validateNote('   ').isValid, isTrue);
      });

      test(
        'counts visible grapheme clusters, including emoji and RTL text',
        () {
          final family = '👨‍👩‍👧‍👦';
          expect(family.characters.length, 1);
          expect(validateNote('a' * 300).isValid, isTrue);
          expect(validateNote('a' * 301).code, InputValidationCode.noteTooLong);
          expect(validateNote(family * 300).isValid, isTrue);
          expect(
            validateNote(family * 301).code,
            InputValidationCode.noteTooLong,
          );
          expect(validateNote('ملاحظة بالعربية').isValid, isTrue);
        },
      );
    });

    test(
      'rejects empty, ambiguous, exponential, non-finite, and negative input',
      () {
        expect(
          validateQuantity('', unit: 'kg').code,
          InputValidationCode.quantityRequired,
        );
        for (final value in ['1,5.2', '1e5', 'NaN', 'Infinity', 'abc']) {
          expect(
            validateQuantity(value, unit: 'kg').code,
            InputValidationCode.quantityInvalid,
            reason: value,
          );
        }
        expect(
          validateQuantity(
            '999999999999999999999999999999999999999',
            unit: 'kg',
          ).code,
          InputValidationCode.quantityTooLarge,
        );
        expect(
          validateQuantity('-1', unit: 'kg').code,
          InputValidationCode.quantityPositive,
        );
        expect(
          validateQuantity('0', unit: 'kg').code,
          InputValidationCode.quantityPositive,
        );
        expect(
          validateQuantity('0', unit: 'kg', allowZero: true).numberValue,
          0,
        );
      },
    );

    test('enforces value and unit-specific precision limits', () {
      expect(
        validateQuantity('100000,001', unit: 'kg').code,
        InputValidationCode.quantityTooLarge,
      );
      expect(
        validateQuantity('1,001', unit: 'unidad').code,
        InputValidationCode.quantityPrecision,
      );
      expect(validateQuantity('1,2345', unit: 'kg').parameters['n'], 3);
      expect(validateQuantity('1', unit: 'kg').isValid, isTrue);
    });
  });

  test('validates units and integer ranges', () {
    expect(validateUnit(null).code, InputValidationCode.unitRequired);
    expect(validateUnit('kg').isValid, isTrue);
    expect(validateUnit('uds').isValid, isTrue);
    expect(normalizeUnit('uds'), 'unidad');
    expect(validateUnit('gallons').code, InputValidationCode.unitUnsupported);
    expect(validateUnit('kg', compatibleUnits: {'g'}).hasError, isTrue);
    expect(
      validateUnit(
        'cda',
        compatibleUnits: compatibleUnitsForCategory('carnes'),
      ).hasError,
      isTrue,
    );
    expect(validateIntegerRange('٣', 1, 365).isValid, isTrue);
    expect(
      validateIntegerRange('366', 1, 365).code,
      InputValidationCode.integerOutOfRange,
    );
  });

  test(
    'expiration date yields a warning when expired and error past ten years',
    () {
      final now = DateTime(2026, 12, 1);
      expect(
        validateExpirationDate(DateTime(2026, 11, 30), now: now).severity,
        ValidationSeverity.warning,
      );
      expect(
        validateExpirationDate(DateTime(2037, 1, 1), now: now).code,
        InputValidationCode.dateTooFar,
      );
      expect(
        validateExpirationDate(DateTime(2036, 12, 1), now: now).isValid,
        isTrue,
      );
    },
  );
}
