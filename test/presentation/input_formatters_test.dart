import 'package:alacena/presentation/widgets/input_formatters.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'quantity formatter normalizes localized digits and decimal separators',
    () {
      const formatter = QuantityInputFormatter();
      final oldValue = TextEditingValue.empty;
      final newValue = TextEditingValue(
        text: '٢,٥',
        selection: const TextSelection.collapsed(offset: 3),
      );

      final result = formatter.formatEditUpdate(oldValue, newValue);

      expect(result.text, '2,5');
      expect(result.selection.extentOffset, 3);
    },
  );

  test(
    'integer formatter accepts localized digits but rejects punctuation',
    () {
      const formatter = IntegerInputFormatter();
      final oldValue = TextEditingValue(
        text: '12',
        selection: const TextSelection.collapsed(offset: 2),
      );
      final localizedValue = TextEditingValue(
        text: '٣٤',
        selection: const TextSelection.collapsed(offset: 2),
      );
      final invalidValue = TextEditingValue(
        text: '3.4',
        selection: const TextSelection.collapsed(offset: 3),
      );

      expect(formatter.formatEditUpdate(oldValue, localizedValue).text, '34');
      expect(formatter.formatEditUpdate(oldValue, invalidValue), oldValue);
    },
  );
}
