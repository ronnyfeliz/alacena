import 'package:alacena/domain/validation/recipe_validation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('recipe name validation', () {
    test('requires a letter and counts visible characters', () {
      expect(validateRecipeName('  '), isNotNull);
      expect(validateRecipeName('🥘'), isNotNull);
      expect(validateRecipeName('ñu'), isNull);
      expect(validateRecipeName(List.filled(80, 'a').join()), isNull);
      expect(validateRecipeName(List.filled(81, 'a').join()), isNotNull);
      expect(validateRecipeName('منسف'), isNull);
    });
  });

  group('recipe text validation', () {
    test('enforces description, note, and step limits', () {
      expect(validateRecipeDescription('a' * 500), isNull);
      expect(validateRecipeDescription('a' * 501), isNotNull);
      expect(validateRecipeNote('a' * 1000), isNull);
      expect(validateRecipeNote('a' * 1001), isNotNull);
      expect(validateRecipeStep('a'), isNull);
      expect(validateRecipeStep('a' * 500), isNull);
      expect(validateRecipeStep('a' * 501), isNotNull);
      expect(validateRecipeStep(' \n '), isNotNull);
    });

    test('removes controls and invisibles but preserves RTL and newlines', () {
      expect(
        sanitizeRecipeText('  وجبة\u200B رائعة\r\nللعائلة\u0001  '),
        'وجبة رائعة\nللعائلة',
      );
      expect(validateRecipeName('وجبة عائلية'), isNull);
    });
  });

  group('recipe numeric fields', () {
    test('validates servings and times at inclusive bounds', () {
      expect(validateRecipeServings('1'), isNull);
      expect(validateRecipeServings('100'), isNull);
      expect(validateRecipeServings('0'), isNotNull);
      expect(validateRecipeServings('101'), isNotNull);
      expect(validateRecipeTime('0'), isNull);
      expect(validateRecipeTime('1440'), isNull);
      expect(validateRecipeTime('1441'), isNotNull);
    });
  });
}
