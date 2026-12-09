import 'package:characters/characters.dart';

enum ValidationSeverity { error, warning }

enum InputValidationCode {
  nameRequired,
  nameTooShort,
  nameTooLong,
  nameNeedsLetter,
  quantityRequired,
  quantityInvalid,
  quantityPositive,
  quantityTooLarge,
  quantityPrecision,
  unitRequired,
  unitUnsupported,
  dateTooFar,
  expired,
  integerOutOfRange,
  photoUnsupported,
  photoTooLarge,
  photoUnreadable,
  noteTooLong,
}

class ValidationResult {
  const ValidationResult.valid({this.numberValue})
    : code = null,
      parameters = const {},
      severity = null;

  const ValidationResult.failure(
    this.code, {
    this.parameters = const {},
    this.severity = ValidationSeverity.error,
    this.numberValue,
  });

  final InputValidationCode? code;
  final Map<String, Object> parameters;
  final ValidationSeverity? severity;
  final double? numberValue;

  bool get isValid => code == null || severity == ValidationSeverity.warning;
  bool get hasError => code != null && severity == ValidationSeverity.error;

  static const success = ValidationResult.valid();
}

class InputValidationException implements Exception {
  const InputValidationException(this.result);

  final ValidationResult result;
}

const supportedUnits = <String>[
  'unidad',
  'g',
  'kg',
  'ml',
  'l',
  'taza',
  'cda',
  'cdta',
  'paquete',
  'lata',
  'docena',
];

const _countUnits = <String>{'unidad', 'paquete', 'lata', 'docena'};
const _unitAliases = <String, String>{
  'ud': 'unidad',
  'uds': 'unidad',
  'unidades': 'unidad',
  'pieza': 'unidad',
  'piezas': 'unidad',
  'g': 'g',
  'gramo': 'g',
  'gramos': 'g',
  'kg': 'kg',
  'kilo': 'kg',
  'kilos': 'kg',
  'kilogramo': 'kg',
  'kilogramos': 'kg',
  'ml': 'ml',
  'mililitro': 'ml',
  'mililitros': 'ml',
  'l': 'l',
  'litro': 'l',
  'litros': 'l',
  'tazas': 'taza',
  'cucharada': 'cda',
  'cucharadas': 'cda',
  'cdas': 'cda',
  'cucharadita': 'cdta',
  'cucharaditas': 'cdta',
  'cdtas': 'cdta',
  'paquetes': 'paquete',
  'latas': 'lata',
  'docenas': 'docena',
};

Set<String> compatibleUnitsForCategory(String category) {
  final normalized = category.toLowerCase();
  return switch (normalized) {
    'carnes' || 'meat' => const {'unidad', 'g', 'kg', 'paquete'},
    'bebidas' ||
    'beverages' ||
    'drinks' => const {'unidad', 'ml', 'l', 'lata', 'paquete'},
    'limpieza' || 'cleaning' => const {'unidad', 'ml', 'l', 'paquete'},
    'granos' || 'grains' => const {
      'unidad',
      'g',
      'kg',
      'taza',
      'paquete',
      'lata',
      'docena',
    },
    'lácteos' || 'lacteos' || 'dairy' => const {
      'unidad',
      'g',
      'kg',
      'ml',
      'l',
      'taza',
      'paquete',
      'lata',
    },
    'especias' || 'spices' || 'condimentos' || 'seasonings' => const {
      'unidad',
      'g',
      'kg',
      'cda',
      'cdta',
      'paquete',
      'lata',
    },
    _ => supportedUnits.toSet(),
  };
}

final _letterPattern = RegExp(r'\p{L}', unicode: true);
final _whitespacePattern = RegExp(r'\s+');
final _quantityPattern = RegExp(r'^(?:\d+(?:[.,]\d+)?|[.,]\d+)$');

const _digitZeroes = <int>[
  0x0030,
  0x0660,
  0x06f0,
  0x07c0,
  0x0966,
  0x09e6,
  0x0a66,
  0x0ae6,
  0x0b66,
  0x0be6,
  0x0c66,
  0x0ce6,
  0x0d66,
  0x0de6,
  0x0e50,
  0x0ed0,
  0x0f20,
  0x1040,
  0x1090,
  0x17e0,
  0x1810,
  0x1946,
  0x19d0,
  0x1a80,
  0x1a90,
  0x1b50,
  0x1bb0,
  0x1c40,
  0x1c50,
  0xa620,
  0xa8d0,
  0xa900,
  0xa9d0,
  0xa9f0,
  0xaa50,
  0xabf0,
  0xff10,
  0x104a0,
  0x10d30,
  0x11066,
  0x110f0,
  0x11136,
  0x111d0,
  0x112f0,
  0x11450,
  0x114d0,
  0x11650,
  0x116c0,
  0x11730,
  0x118e0,
  0x11950,
  0x11c50,
  0x11d50,
  0x11da0,
  0x11f50,
  0x16a60,
  0x16ac0,
  0x16b50,
  0x1d7ce,
  0x1d7d8,
  0x1d7e2,
  0x1d7ec,
  0x1d7f6,
  0x1e140,
  0x1e2f0,
  0x1e4f0,
];

String sanitizeName(String value) {
  final sanitized = StringBuffer();
  for (final rune in value.runes) {
    if (rune == 0x0009 || rune == 0x000a || rune == 0x000d) {
      sanitized.write(' ');
    } else if (!_isInvisibleOrControl(rune)) {
      sanitized.writeCharCode(rune);
    }
  }
  return sanitized.toString().trim().replaceAll(_whitespacePattern, ' ');
}

String sanitizeEditableText(String value) {
  final sanitized = StringBuffer();
  for (final rune in value.runes) {
    if (rune == 0x0009 || rune == 0x000a || rune == 0x000d) {
      sanitized.write(' ');
    } else if (!_isInvisibleOrControl(rune)) {
      sanitized.writeCharCode(rune);
    }
  }
  return sanitized.toString().replaceAll(RegExp(r'\s{2,}'), ' ');
}

String sanitizeNoteInput(String value) {
  final normalized = StringBuffer();
  for (final rune in value.runes) {
    if (rune == 0x000a) {
      normalized.write('\n');
    } else if (rune == 0x0009 || rune == 0x000d) {
      normalized.write(' ');
    } else if (!_isInvisibleOrControl(rune)) {
      normalized.writeCharCode(rune);
    }
  }
  return normalized.toString();
}

String? normalizeNote(String? value) {
  if (value == null || value.isEmpty) return null;
  final note = sanitizeNoteInput(value).trim();
  return note.isEmpty ? null : note;
}

ValidationResult validateNote(String? value) {
  final note = normalizeNote(value);
  if (note == null) return ValidationResult.success;
  final length = note.characters.length;
  if (length > 300) {
    return const ValidationResult.failure(
      InputValidationCode.noteTooLong,
      parameters: {'max': 300},
    );
  }
  return ValidationResult.success;
}

ValidationResult validateName(String value) {
  final name = sanitizeName(value);
  if (name.isEmpty) {
    return const ValidationResult.failure(InputValidationCode.nameRequired);
  }
  final length = name.characters.length;
  if (length < 2) {
    return const ValidationResult.failure(
      InputValidationCode.nameTooShort,
      parameters: {'min': 2},
    );
  }
  if (length > 60) {
    return const ValidationResult.failure(
      InputValidationCode.nameTooLong,
      parameters: {'max': 60},
    );
  }
  if (!_letterPattern.hasMatch(name)) {
    return const ValidationResult.failure(InputValidationCode.nameNeedsLetter);
  }
  return ValidationResult.success;
}

String normalizeDecimalDigits(String value) {
  final normalized = StringBuffer();
  for (final rune in value.runes) {
    if (rune == 0x066b) {
      normalized.write('.');
      continue;
    }
    var digit = rune;
    for (final zero in _digitZeroes) {
      if (rune >= zero && rune <= zero + 9) {
        digit = 0x30 + rune - zero;
        break;
      }
    }
    normalized.writeCharCode(digit);
  }
  return normalized.toString();
}

ValidationResult validateQuantity(
  String value, {
  required String unit,
  bool allowZero = false,
}) {
  final normalized = normalizeDecimalDigits(value.trim());
  if (normalized.isEmpty) {
    return const ValidationResult.failure(InputValidationCode.quantityRequired);
  }
  if (normalized.startsWith('-') &&
      _quantityPattern.hasMatch(normalized.substring(1))) {
    return const ValidationResult.failure(InputValidationCode.quantityPositive);
  }
  if (!_quantityPattern.hasMatch(normalized)) {
    return const ValidationResult.failure(InputValidationCode.quantityInvalid);
  }
  final amount = double.tryParse(normalized.replaceAll(',', '.'));
  if (amount == null || !amount.isFinite) {
    return const ValidationResult.failure(InputValidationCode.quantityInvalid);
  }
  if (amount < 0 || (!allowZero && amount == 0)) {
    return const ValidationResult.failure(InputValidationCode.quantityPositive);
  }
  if (amount > 100000) {
    return const ValidationResult.failure(
      InputValidationCode.quantityTooLarge,
      parameters: {'max': 100000},
    );
  }
  final maximumDecimals = _countUnits.contains(normalizeUnit(unit)) ? 0 : 3;
  final separator = normalized.indexOf(RegExp('[.,]'));
  final decimals = separator < 0 ? 0 : normalized.length - separator - 1;
  if (decimals > maximumDecimals) {
    return ValidationResult.failure(
      InputValidationCode.quantityPrecision,
      parameters: {'n': maximumDecimals},
    );
  }
  return ValidationResult.valid(numberValue: amount);
}

ValidationResult validateUnit(String? unit, {Set<String>? compatibleUnits}) {
  final clean = unit?.trim() ?? '';
  if (clean.isEmpty) {
    return const ValidationResult.failure(InputValidationCode.unitRequired);
  }
  final normalized = normalizeUnit(clean);
  final normalizedCompatible = compatibleUnits?.map(normalizeUnit).toSet();
  if (!supportedUnits.contains(normalized) ||
      (normalizedCompatible != null &&
          !normalizedCompatible.contains(normalized))) {
    return ValidationResult.failure(
      InputValidationCode.unitUnsupported,
      parameters: {'unit': clean},
    );
  }
  return ValidationResult.success;
}

String normalizeUnit(String unit) {
  final clean = unit.trim().toLowerCase();
  return _unitAliases[clean] ?? clean;
}

ValidationResult validateIntegerRange(String value, int min, int max) {
  final normalized = normalizeDecimalDigits(value.trim());
  final number = int.tryParse(normalized);
  if (number == null || number < min || number > max) {
    return ValidationResult.failure(
      InputValidationCode.integerOutOfRange,
      parameters: {'min': min, 'max': max},
    );
  }
  return ValidationResult.success;
}

ValidationResult validateExpirationDate(DateTime? date, {DateTime? now}) {
  if (date == null) return ValidationResult.success;
  final today = now ?? DateTime.now();
  final maximum = DateTime(today.year + 10, today.month, today.day);
  final selectedDay = DateTime(date.year, date.month, date.day);
  if (selectedDay.isAfter(maximum)) {
    return const ValidationResult.failure(InputValidationCode.dateTooFar);
  }
  if (selectedDay.isBefore(DateTime(today.year, today.month, today.day))) {
    return const ValidationResult.failure(
      InputValidationCode.expired,
      severity: ValidationSeverity.warning,
    );
  }
  return ValidationResult.success;
}

ValidationResult validatePantryInput({
  required String name,
  required String category,
  required double? quantity,
  required String? unit,
  required DateTime? expiresAt,
  bool allowZeroQuantity = false,
  bool enforceCompatibleUnit = true,
}) {
  final nameResult = validateName(name);
  if (nameResult.hasError) return nameResult;
  final unitResult = validateUnit(
    unit,
    compatibleUnits: enforceCompatibleUnit
        ? compatibleUnitsForCategory(category)
        : null,
  );
  if (unitResult.hasError) return unitResult;
  final quantityResult = validateQuantity(
    _numberAsInput(quantity),
    unit: unit!,
    allowZero: allowZeroQuantity,
  );
  if (quantityResult.hasError) return quantityResult;
  return validateExpirationDate(expiresAt);
}

ValidationResult validateShoppingInput({
  required String name,
  required double? quantity,
  required String? unit,
}) {
  final nameResult = validateName(name);
  if (nameResult.hasError) return nameResult;
  final unitResult = validateUnit(unit);
  if (unitResult.hasError) return unitResult;
  return validateQuantity(_numberAsInput(quantity), unit: unit!);
}

String _numberAsInput(double? value) {
  if (value == null) return '';
  final text = value.toString();
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}

bool _isInvisibleOrControl(int rune) =>
    rune <= 0x001f ||
    (rune >= 0x007f && rune <= 0x009f) ||
    rune == 0x00ad ||
    rune == 0x034f ||
    (rune >= 0x061c && rune <= 0x061c) ||
    (rune == 0x200b || rune == 0x200e || rune == 0x200f) ||
    (rune >= 0x202a && rune <= 0x202e) ||
    (rune >= 0x2060 && rune <= 0x206f) ||
    rune == 0xfeff;
