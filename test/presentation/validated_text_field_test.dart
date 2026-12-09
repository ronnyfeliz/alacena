import 'package:alacena/domain/validation/input_validation.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/presentation/widgets/input_formatters.dart';
import 'package:alacena/presentation/widgets/validated_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'note formatter leaves active IME composition and typing spaces intact',
    () {
      const formatter = NoteInputFormatter();
      const composing = TextEditingValue(
        text: '漢字',
        composing: TextRange(start: 0, end: 2),
      );

      expect(
        formatter.formatEditUpdate(TextEditingValue.empty, composing),
        composing,
      );
      const trailingSpace = TextEditingValue(
        text: 'arroz ',
        selection: TextSelection.collapsed(offset: 6),
      );
      expect(
        formatter.formatEditUpdate(TextEditingValue.empty, trailingSpace).text,
        'arroz ',
      );
    },
  );

  testWidgets('shows validation errors and clears them after correction', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final key = GlobalKey<ValidatedTextFieldState>();

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ValidatedTextField(
            key: key,
            controller: controller,
            label: 'Name',
            validator: validateName,
            errorText: (_) => 'Enter a name.',
          ),
        ),
      ),
    );

    expect(key.currentState!.validateAndFocus(), isFalse);
    await tester.pump();
    expect(find.text('Enter a name.'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));

    await tester.enterText(find.byType(TextField), 'Rice');
    await tester.pump();
    expect(find.text('Enter a name.'), findsNothing);
  });

  testWidgets(
    'optional note accepts empty text and reports grapheme overflow',
    (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      final key = GlobalKey<ValidatedTextFieldState>();

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ValidatedTextField(
              key: key,
              controller: controller,
              label: 'Note',
              validator: validateNote,
              errorText: (_) => 'The note cannot exceed 300 characters.',
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.newline,
              inputFormatters: const [NoteInputFormatter()],
              minLines: 2,
              maxLines: 4,
              counterLimit: 300,
              counterTextBuilder: (count, limit) => '$count/$limit',
              helperText: 'Optional',
              semanticLabel: 'Note, optional',
            ),
          ),
        ),
      );

      expect(key.currentState!.validateAndFocus(), isTrue);
      await tester.pump();
      expect(find.text('Note cannot exceed 300 characters.'), findsNothing);
      expect(find.text('0/300'), findsOneWidget);
      expect(find.text('Optional'), findsOneWidget);

      final oversized = 'a' * 301;
      await tester.enterText(find.byType(TextField), oversized);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(controller.text, oversized);
      expect(find.text('301/300'), findsOneWidget);
      expect(
        find.text('The note cannot exceed 300 characters.'),
        findsOneWidget,
      );
    },
  );
}
