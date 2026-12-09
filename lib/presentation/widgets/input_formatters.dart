import 'package:characters/characters.dart';
import 'package:flutter/services.dart';

import '../../domain/validation/input_validation.dart';

class NameInputFormatter extends TextInputFormatter {
  const NameInputFormatter({this.maxGraphemes = 60});

  final int maxGraphemes;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.composing.isValid && !newValue.composing.isCollapsed) {
      return newValue;
    }
    final text = sanitizeEditableText(newValue.text);
    final graphemes = text.characters;
    final limited = graphemes.length > maxGraphemes
        ? graphemes.take(maxGraphemes).toString()
        : text;
    final cursor = newValue.selection.extentOffset;
    return newValue.copyWith(
      text: limited,
      selection: TextSelection.collapsed(
        offset: cursor.clamp(0, limited.length),
      ),
      composing: TextRange.empty,
    );
  }
}

class QuantityInputFormatter extends TextInputFormatter {
  const QuantityInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.composing.isValid && !newValue.composing.isCollapsed) {
      return newValue;
    }
    final normalized = normalizeDecimalDigits(newValue.text);
    if (normalized.runes.any(
      (rune) => !(rune >= 0x30 && rune <= 0x39) && rune != 0x2c && rune != 0x2e,
    )) {
      return oldValue;
    }
    if (RegExp(r'[.,]').allMatches(normalized).length > 1) return oldValue;
    final cursor = newValue.selection.extentOffset;
    return newValue.copyWith(
      text: normalized,
      selection: TextSelection.collapsed(
        offset: cursor.clamp(0, normalized.length),
      ),
      composing: TextRange.empty,
    );
  }
}

class IntegerInputFormatter extends TextInputFormatter {
  const IntegerInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.composing.isValid && !newValue.composing.isCollapsed) {
      return newValue;
    }
    final normalized = normalizeDecimalDigits(newValue.text);
    if (normalized.runes.any((rune) => rune < 0x30 || rune > 0x39)) {
      return oldValue;
    }
    final cursor = newValue.selection.extentOffset;
    return newValue.copyWith(
      text: normalized,
      selection: TextSelection.collapsed(
        offset: cursor.clamp(0, normalized.length),
      ),
      composing: TextRange.empty,
    );
  }
}

class NoteInputFormatter extends TextInputFormatter {
  const NoteInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.composing.isValid && !newValue.composing.isCollapsed) {
      return newValue;
    }
    final normalized = sanitizeNoteInput(newValue.text);
    final cursor = newValue.selection.extentOffset;
    return newValue.copyWith(
      text: normalized,
      selection: TextSelection.collapsed(
        offset: cursor.clamp(0, normalized.length),
      ),
      composing: TextRange.empty,
    );
  }
}
