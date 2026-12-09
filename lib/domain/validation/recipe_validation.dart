import 'package:characters/characters.dart';

import 'input_validation.dart';

enum RecipeField {
  name,
  description,
  note,
  ingredientNote,
  step,
  servings,
  time,
}

class RecipeValidationFailure {
  const RecipeValidationFailure(this.field, this.messageCode);

  final RecipeField field;
  final String messageCode;
}

String sanitizeRecipeText(String value) {
  final result = StringBuffer();
  final normalizedLineEndings = value
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n');
  for (final rune in normalizedLineEndings.runes) {
    if (rune == 0x000a) {
      result.write('\n');
    } else if (rune == 0x0009) {
      result.write(' ');
    } else if (rune >= 0x20 &&
        rune != 0x7f &&
        !(rune >= 0x80 && rune <= 0x9f) &&
        !const {
          0x00ad,
          0x034f,
          0x061c,
          0x115f,
          0x1160,
          0x17b4,
          0x17b5,
          0x180e,
          0x200b,
          0x200c,
          0x200d,
          0x2060,
          0xfeff,
        }.contains(rune)) {
      result.writeCharCode(rune);
    }
  }
  return result.toString().trim();
}

RecipeValidationFailure? validateRecipeName(String value) {
  final name = sanitizeName(value);
  if (name.isEmpty) {
    return const RecipeValidationFailure(RecipeField.name, 'required');
  }
  final length = name.characters.length;
  if (length < 2) {
    return const RecipeValidationFailure(RecipeField.name, 'tooShort');
  }
  if (length > 80) {
    return const RecipeValidationFailure(RecipeField.name, 'tooLong');
  }
  if (!RegExp(r'\p{L}', unicode: true).hasMatch(name)) {
    return const RecipeValidationFailure(RecipeField.name, 'needsLetter');
  }
  return null;
}

RecipeValidationFailure? validateRecipeDescription(String value) =>
    sanitizeRecipeText(value).characters.length > 500
    ? const RecipeValidationFailure(RecipeField.description, 'tooLong')
    : null;

RecipeValidationFailure? validateRecipeNote(String value) =>
    sanitizeRecipeText(value).characters.length > 1000
    ? const RecipeValidationFailure(RecipeField.note, 'tooLong')
    : null;

RecipeValidationFailure? validateRecipeStep(String value) {
  final text = sanitizeRecipeText(value);
  final length = text.characters.length;
  if (length == 0 || length > 500) {
    return const RecipeValidationFailure(RecipeField.step, 'invalidLength');
  }
  return null;
}

RecipeValidationFailure? validateRecipeServings(String value) {
  final result = validateIntegerRange(value, 1, 100);
  return result.hasError
      ? const RecipeValidationFailure(RecipeField.servings, 'outOfRange')
      : null;
}

RecipeValidationFailure? validateRecipeTime(String value) {
  final result = validateIntegerRange(value, 0, 1440);
  return result.hasError
      ? const RecipeValidationFailure(RecipeField.time, 'outOfRange')
      : null;
}
