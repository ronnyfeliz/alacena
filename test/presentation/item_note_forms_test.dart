import 'package:alacena/app.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/repositories/repositories.dart';
import 'package:alacena/domain/validation/input_validation.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('pantry form saves empty notes and supports note edits', (
    tester,
  ) async {
    final repository = _PantryRepository();
    await tester.pumpWidget(_appFor(const PantryScreen(), repository, null));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Nota, opcional'), findsOneWidget);
    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogFields.at(0), 'Yuca');
    await tester.enterText(dialogFields.at(1), '1');
    await _selectUnit(tester, 1, 'kg');
    await _tapDialogSave(tester);
    await tester.pumpAndSettle();
    expect(repository.items.single.note, isNull);
    final savesBeforeReadOnly = repository.saveCalls;

    await tester.tap(find.text('Yuca'));
    await tester.pumpAndSettle();
    expect(dialogFields, findsNothing);
    expect(find.widgetWithText(TextButton, 'Cerrar'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Editar'), findsOneWidget);
    expect(find.text('1 kg'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cerrar'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(repository.saveCalls, savesBeforeReadOnly);

    await tester.tap(find.text('Yuca'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Editar'));
    await tester.pumpAndSettle();
    final noteField = find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == 'Nota',
    );
    await tester.enterText(noteField, 'Para el sancocho');
    expect(
      tester.widget<TextField>(noteField).controller?.text,
      'Para el sancocho',
    );
    await _tapDialogSave(tester);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(repository.items.single.note, 'Para el sancocho');
    expect(find.text('Para el sancocho'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('shopping form saves empty notes and supports note edits', (
    tester,
  ) async {
    final repository = _ShoppingRepository();
    await tester.pumpWidget(_appFor(const ShoppingScreen(), null, repository));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Nota, opcional'), findsOneWidget);
    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogFields.at(0), 'Arroz');
    await tester.enterText(dialogFields.at(1), '1');
    await _selectUnit(tester, 0, 'kg');
    await _tapDialogSave(tester);
    await tester.pumpAndSettle();
    expect(repository.items.single.note, isNull);
    final updatesBeforeReadOnly = repository.updateCalls;

    await tester.tap(find.text('Arroz'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      findsNothing,
    );
    expect(find.widgetWithText(TextButton, 'Cerrar'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Editar'), findsOneWidget);
    expect(find.text('1 kg'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cerrar'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(repository.updateCalls, updatesBeforeReadOnly);

    await tester.tap(find.text('Arroz'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Editar'));
    await tester.pumpAndSettle();
    final noteField = find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == 'Nota',
    );
    await tester.enterText(noteField, 'Integral');
    expect(tester.widget<TextField>(noteField).controller?.text, 'Integral');
    await _tapDialogSave(tester);
    await tester.pumpAndSettle();
    expect(repository.items.single.note, 'Integral');
    expect(find.text('Integral'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('read-only details show pantry metadata without mutating data', (
    tester,
  ) async {
    final pantryRepo = _PantryRepository()
      ..items.add(
        PantryItem(
          id: 'p1',
          name: 'Leche',
          category: 'lácteos',
          quantity: 2,
          unit: 'l',
          location: 'Nevera',
          expiresAt: DateTime(2020, 1, 1),
          note: 'Descremada',
          isAssumed: true,
        ),
      );
    await tester.pumpWidget(_appFor(const PantryScreen(), pantryRepo, null));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Leche'));
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    expect(
      find.descendant(of: dialog, matching: find.byType(TextField)),
      findsNothing,
    );
    expect(find.descendant(of: dialog, matching: find.text('Lácteos')), findsOneWidget);
    expect(find.descendant(of: dialog, matching: find.text('2 l')), findsOneWidget);
    expect(find.descendant(of: dialog, matching: find.text('Nevera')), findsOneWidget);
    expect(find.descendant(of: dialog, matching: find.text('Vencimiento')), findsOneWidget);
    expect(
      find.descendant(
        of: dialog,
        matching: find.textContaining('Este producto ya está vencido.'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('Básicos asumidos')),
      findsOneWidget,
    );
    expect(find.descendant(of: dialog, matching: find.text('Descremada')), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cerrar'));
    await tester.pumpAndSettle();
    expect(pantryRepo.saveCalls, 0);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('read-only details handle minimal shopping items without mutating data', (
    tester,
  ) async {
    final shoppingRepo = _ShoppingRepository()
      ..items.add(const ShoppingItem(id: 's1', name: 'Sal'));
    await tester.pumpWidget(_appFor(const ShoppingScreen(), null, shoppingRepo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sal'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      findsNothing,
    );
    expect(find.widgetWithText(TextButton, 'Cerrar'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Editar'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Cerrar'));
    await tester.pumpAndSettle();
    expect(shoppingRepo.updateCalls, 0);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

Widget _appFor(
  Widget home,
  _PantryRepository? pantryRepository,
  _ShoppingRepository? shoppingRepository,
) => ProviderScope(
  overrides: [
    if (pantryRepository != null)
      pantryRepositoryProvider.overrideWithValue(pantryRepository),
    if (shoppingRepository != null)
      shoppingRepositoryProvider.overrideWithValue(shoppingRepository),
  ],
  child: MaterialApp(
    locale: const Locale('es'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

Future<void> _selectUnit(
  WidgetTester tester,
  int dropdownIndex,
  String unit,
) async {
  await tester.tap(
    find.byType(DropdownButtonFormField<String>).at(dropdownIndex),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(unit).last);
  await tester.pumpAndSettle();
}

Future<void> _tapDialogSave(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
}

class _PantryRepository implements PantryRepository {
  final List<PantryItem> items = [];
  int saveCalls = 0;

  @override
  Future<List<PantryItem>> getAll() async => List.of(items);

  @override
  Future<void> save(PantryItem item) async {
    saveCalls++;
    items.removeWhere((existing) => existing.id == item.id);
    items.add(
      PantryItem(
        id: item.id,
        name: item.name,
        category: item.category,
        quantity: item.quantity,
        unit: item.unit,
        location: item.location,
        expiresAt: item.expiresAt,
        photoPath: item.photoPath,
        note: normalizeNote(item.note),
        ingredientId: item.ingredientId,
        isAssumed: item.isAssumed,
      ),
    );
  }

  @override
  Future<void> delete(String id) async =>
      items.removeWhere((item) => item.id == id);

  @override
  Future<void> restoreDeleted(String id) async {}
}

class _ShoppingRepository implements ShoppingRepository {
  final List<ShoppingItem> items = [];
  int updateCalls = 0;

  @override
  Future<List<ShoppingItem>> getAll() async => List.of(items);

  @override
  Future<void> add(ShoppingItem item) async => items.add(_normalized(item));

  @override
  Future<void> update(ShoppingItem item) async {
    updateCalls++;
    final index = items.indexWhere((existing) => existing.id == item.id);
    if (index >= 0) items[index] = _normalized(item);
  }

  ShoppingItem _normalized(ShoppingItem item) => ShoppingItem(
    id: item.id,
    name: item.name,
    quantity: item.quantity,
    unit: item.unit,
    photoPath: item.photoPath,
    note: normalizeNote(item.note),
    ingredientId: item.ingredientId,
  );

  @override
  Future<String?> markBought(String id) async => null;

  @override
  Future<void> delete(String id) async =>
      items.removeWhere((item) => item.id == id);

  @override
  Future<void> restoreDeleted(String id) async {}
}
