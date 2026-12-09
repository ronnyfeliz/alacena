import 'package:alacena/app.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/repositories/repositories.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'pantry counter tracks unique products and updates on add/delete',
    (tester) async {
      final repo = _FakePantryRepository([
        const PantryItem(
          id: '11111111-1111-1111-1111-111111111111',
          name: 'Arroz',
          category: 'granos',
          quantity: 10,
          unit: 'kg',
        ),
      ]);
      await tester.pumpWidget(_buildPantryApp(repo));
      await tester.pumpAndSettle();

      // Shows unique product count (1), NOT sum of units (10).
      expect(find.text('1 producto registrado'), findsOneWidget);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      final dialogFields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(dialogFields.at(0), 'Leche');
      await tester.enterText(dialogFields.at(1), '2');
      await tester.tap(find.byType(DropdownButtonFormField<String>).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('l').last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
      await tester.pumpAndSettle();

      expect(find.text('2 productos registrados'), findsOneWidget);

      // Delete first item and confirm.
      await tester.tap(find.byTooltip('Eliminar').first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
      await tester.pumpAndSettle();

      expect(find.text('1 producto registrado'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'global search and combinable filters work together and clear cleanly',
    (tester) async {
      final today = DateTime.now();
      final repo = _FakePantryRepository([
        PantryItem(
          id: '11111111-1111-1111-1111-111111111111',
          name: 'Plátano Maduro',
          category: 'víveres',
          quantity: 1,
          unit: 'unidad',
          location: 'Canasta',
          expiresAt: today.subtract(const Duration(days: 2)),
          note: 'Para mangú',
        ),
        PantryItem(
          id: '22222222-2222-2222-2222-222222222222',
          name: 'Leche Fresca',
          category: 'lácteos',
          quantity: 4,
          unit: 'l',
          location: 'Nevera',
          expiresAt: today.add(const Duration(days: 3)),
        ),
        const PantryItem(
          id: '33333333-3333-3333-3333-333333333333',
          name: 'Aceite Verde',
          category: 'condimentos',
          quantity: 2,
          unit: 'l',
          location: 'Alacena',
        ),
      ]);

      await tester.pumpWidget(_buildPantryApp(repo));
      await tester.pumpAndSettle();

      expect(find.text('3 productos registrados'), findsOneWidget);

      // Accent-insensitive global search across notes/categories.
      final searchField = find.byWidgetPredicate(
        (w) =>
            w is TextField &&
            w.decoration?.hintText ==
                'Buscar por nombre, categoría, ubicación o nota',
      );
      await tester.enterText(searchField, 'platano mangu');
      await tester.pumpAndSettle();

      expect(find.text('3 productos registrados'), findsOneWidget);
      expect(find.text('Mostrando 1 de 3'), findsOneWidget);
      expect(find.text('Plátano Maduro'), findsOneWidget);
      expect(find.text('Leche Fresca'), findsNothing);

      // Clear search with button.
      await tester.tap(find.byTooltip('Limpiar búsqueda'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Aceite Verde'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Aceite Verde'), findsOneWidget);

      // Expand smart filters and combine Category + Expiration + Quantity + Location.
      final filtersChip = find.widgetWithText(FilterChip, 'Filtros');
      await tester.scrollUntilVisible(
        filtersChip,
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(filtersChip);
      await tester.pumpAndSettle();

      Future<void> tapFilter(String label) async {
        final chip = find.widgetWithText(FilterChip, label);
        await tester.ensureVisible(chip);
        await tester.tap(chip);
        await tester.pumpAndSettle();
      }

      await tapFilter('Lácteos');
      await tapFilter('Próximos a vencer');
      await tapFilter('Disponible (> 1)');
      await tapFilter('Nevera');

      expect(find.text('Mostrando 1 de 3'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Leche Fresca'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Leche Fresca'), findsOneWidget);
      expect(find.text('Plátano Maduro'), findsNothing);
      expect(find.text('Aceite Verde'), findsNothing);

      // Combining search + active filters narrows further -> empty state.
      await tester.scrollUntilVisible(
        searchField,
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(searchField, 'aceite');
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('No se encontraron productos con los criterios actuales.'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('No se encontraron productos con los criterios actuales.'),
        findsOneWidget,
      );

      // Clear all from empty state restores all 3 items.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -250));
      await tester.pumpAndSettle();
      final clearBtn = find.widgetWithText(FilledButton, 'Limpiar filtros');
      await tester.tap(clearBtn);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 500));
      await tester.pumpAndSettle();
      expect(find.text('Mostrando 1 de 3'), findsNothing);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -180));
      await tester.pumpAndSettle();
      expect(find.text('Plátano Maduro'), findsOneWidget);
      expect(find.text('Leche Fresca'), findsOneWidget);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(find.text('Aceite Verde'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('pantry search and filter panel render cleanly on small screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repo = _FakePantryRepository([
      const PantryItem(
        id: '1',
        name: 'Arroz',
        category: 'granos',
        quantity: 2,
        unit: 'kg',
        location: 'Alacena',
      ),
    ]);
    await tester.pumpWidget(_buildPantryApp(repo));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -200));
    await tester.pumpAndSettle();
    final filtersChip = find.widgetWithText(FilterChip, 'Filtros');
    await tester.tap(filtersChip);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

Widget _buildPantryApp(_FakePantryRepository repository) => ProviderScope(
  overrides: [pantryRepositoryProvider.overrideWithValue(repository)],
  child: const MaterialApp(
    locale: Locale('es'),
    localizationsDelegates: [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: PantryScreen(),
  ),
);

class _FakePantryRepository implements PantryRepository {
  _FakePantryRepository(List<PantryItem> initial) : items = List.of(initial);

  final List<PantryItem> items;

  @override
  Future<List<PantryItem>> getAll() async => List.of(items);

  @override
  Future<void> save(PantryItem item) async {
    items.removeWhere((existing) => existing.id == item.id);
    items.add(item);
  }

  @override
  Future<void> delete(String id) async {
    items.removeWhere((item) => item.id == id);
  }

  @override
  Future<void> restoreDeleted(String id) async {}
}
