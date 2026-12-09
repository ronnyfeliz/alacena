import 'package:alacena/app.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/repositories/repositories.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:alacena/presentation/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakePantryRepository implements PantryRepository {
  _FakePantryRepository(this.items);

  final List<PantryItem> items;

  @override
  Future<List<PantryItem>> getAll() async => List.of(items);

  @override
  Future<void> save(PantryItem item) async {
    final idx = items.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      items[idx] = item;
    } else {
      items.add(item);
    }
  }

  @override
  Future<void> delete(String id) async {
    items.removeWhere((e) => e.id == id);
  }

  @override
  Future<void> restoreDeleted(String id) async {}
}

class _FakeShoppingRepository implements ShoppingRepository {
  _FakeShoppingRepository(this.items);

  final List<ShoppingItem> items;
  final List<String> boughtIds = [];

  @override
  Future<List<ShoppingItem>> getAll() async => List.of(items);

  @override
  Future<void> add(ShoppingItem item) async {
    items.add(
      ShoppingItem(
        id: item.id.isEmpty ? 'shop-${items.length + 1}' : item.id,
        name: item.name,
        quantity: item.quantity,
        unit: item.unit,
      ),
    );
  }

  @override
  Future<void> update(ShoppingItem item) async {
    final idx = items.indexWhere((e) => e.id == item.id);
    if (idx >= 0) items[idx] = item;
  }

  @override
  Future<void> delete(String id) async {
    items.removeWhere((e) => e.id == id);
  }

  @override
  Future<void> restoreDeleted(String id) async {}

  @override
  Future<String?> markBought(String id) async {
    boughtIds.add(id);
    items.removeWhere((e) => e.id == id);
    return 'history-$id';
  }
}

Widget _wrapApp(Widget home, {List<dynamic> overrides = const []}) {
  return ProviderScope(
    overrides: overrides.cast(),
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
}

void main() {
  tearDown(AppToast.dismiss);

  testWidgets('AppToast shows, deduplicates, does not block taps, and auto-dismisses', (
    tester,
  ) async {
    var buttonTapCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Column(
              children: [
                ElevatedButton(
                  onPressed: () {
                    AppToast.show(
                      context,
                      message: 'Artículo guardado',
                      type: AppToastType.success,
                      duration: const Duration(milliseconds: 1200),
                    );
                    // Simultaneous duplicate should not create a second banner.
                    AppToast.show(
                      context,
                      message: 'Artículo guardado',
                      type: AppToastType.success,
                      duration: const Duration(milliseconds: 1200),
                    );
                  },
                  child: const Text('Show Toast'),
                ),
                ElevatedButton(
                  onPressed: () => buttonTapCount++,
                  child: const Text('Interactive Button'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show Toast'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const ValueKey('app_toast_banner')), findsOneWidget);
    expect(find.text('Artículo guardado'), findsOneWidget);

    // Underlying UI remains interactive while toast is visible.
    await tester.tap(find.text('Interactive Button'));
    expect(buttonTapCount, 1);

    // Auto-dismisses after duration + exit animation.
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byKey(const ValueKey('app_toast_banner')), findsNothing);
  });

  testWidgets('PantryScreen long press opens pantry context menu and updates item with toast', (
    tester,
  ) async {
    final pantryRepo = _FakePantryRepository([
      const PantryItem(
        id: 'p1',
        name: 'Arroz Blanco',
        category: 'Granos',
        quantity: 3,
        unit: 'lb',
      ),
    ]);
    final shoppingRepo = _FakeShoppingRepository([]);

    await tester.pumpWidget(
      _wrapApp(
        const PantryScreen(),
        overrides: [
          pantryRepositoryProvider.overrideWithValue(pantryRepo),
          shoppingRepositoryProvider.overrideWithValue(shoppingRepo),
          pantryItemsProvider.overrideWith((ref) => pantryRepo.getAll()),
          shoppingItemsProvider.overrideWith((ref) => shoppingRepo.getAll()),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Arroz Blanco'));
    await tester.pumpAndSettle();

    expect(find.text('Ver detalles'), findsOneWidget);
    expect(find.text('Editar cantidad'), findsOneWidget);
    expect(find.text('Actualizar información'), findsOneWidget);
    expect(find.text('Marcar como agotado'), findsOneWidget);
    expect(find.text('Agregar a la lista de compras'), findsOneWidget);
    expect(find.text('Eliminar'), findsOneWidget);

    await tester.tap(find.text('Marcar como agotado'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(pantryRepo.items.single.quantity, 0);
    expect(find.text('Artículo marcado como agotado'), findsOneWidget);

    // Let toast timer finish cleanly.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 250));
  });

  testWidgets('ShoppingScreen long press marks item bought and shows green toast', (
    tester,
  ) async {
    final pantryRepo = _FakePantryRepository([]);
    final shoppingRepo = _FakeShoppingRepository([
      const ShoppingItem(
        id: 's1',
        name: 'Aguacate',
        quantity: 2,
        unit: 'uds',
      ),
    ]);

    await tester.pumpWidget(
      _wrapApp(
        const ShoppingScreen(),
        overrides: [
          pantryRepositoryProvider.overrideWithValue(pantryRepo),
          shoppingRepositoryProvider.overrideWithValue(shoppingRepo),
          pantryItemsProvider.overrideWith((ref) => pantryRepo.getAll()),
          shoppingItemsProvider.overrideWith((ref) => shoppingRepo.getAll()),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Aguacate'));
    await tester.pumpAndSettle();

    expect(find.text('Ver detalles'), findsOneWidget);
    expect(find.text('Editar información'), findsOneWidget);
    expect(find.text('Marcar como comprado'), findsOneWidget);
    expect(find.text('Agregar a la despensa'), findsOneWidget);

    await tester.tap(find.text('Marcar como comprado'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(shoppingRepo.boughtIds, contains('s1'));
    expect(find.text('Artículo marcado como comprado'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 250));
  });

  testWidgets('DishesScreen displays Ideal and Random modes and context-adapts recipe actions', (
    tester,
  ) async {
    const seedDish = Dish(
      id: 'seed-1',
      name: 'Mangú',
      meal: 'desayuno',
      mealTypes: ['cualquier'],
      ingredients: [DishIngredient(name: 'plátano verde', amount: 2, unit: 'uds')],
      steps: ['Hervir y majar'],
      source: 'seed',
    );
    const userDish = Dish(
      id: 'user-1',
      name: 'Mi Receta Especial',
      meal: 'almuerzo',
      mealTypes: ['cualquier'],
      ingredients: [DishIngredient(name: 'arroz', amount: 1, unit: 'taza')],
      steps: ['Cocinar'],
      source: 'user',
    );

    await tester.pumpWidget(
      _wrapApp(
        const DishesScreen(),
        overrides: [
          suggestionInputsProvider.overrideWith(
            (ref) async => const SuggestionInputs(
              dishes: [seedDish, userDish],
              pantryItems: [PantryItem(id: 'p1', name: 'plátano verde')],
              aliases: {},
              assumedBasics: [],
            ),
          ),
          dishesProvider.overrideWith((ref) async => [seedDish, userDish]),
          pantryItemsProvider.overrideWith(
            (ref) async => const [PantryItem(id: 'p1', name: 'plátano verde')],
          ),
          assumedBasicsProvider.overrideWith((ref) async => const []),
          aliasesProvider.overrideWith((ref) async => const {}),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Both independent recommendation buttons exist.
    expect(find.byKey(const ValueKey('ideal_dish_button')), findsOneWidget);
    expect(find.byKey(const ValueKey('random_dish_button')), findsOneWidget);
    expect(find.text('Platillo ideal'), findsOneWidget);
    expect(find.text('Platillo aleatorio'), findsOneWidget);

    // Long press on seed dish: shows recipe actions but hides Edit & Delete.
    await tester.longPress(find.text('Mangú'));
    await tester.pumpAndSettle();
    expect(find.text('Ver receta completa'), findsOneWidget);
    expect(find.text('Agregar a favoritos'), findsOneWidget);
    expect(find.text('Agregar ingredientes a la lista'), findsOneWidget);
    expect(find.text('Compartir'), findsOneWidget);
    expect(find.text('Editar'), findsNothing);
    expect(find.text('Eliminar'), findsNothing);

    // Dismiss sheet by tapping outside (barrier).
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Long press on user dish: shows Edit & Delete in addition to common actions.
    await tester.longPress(find.text('Mi Receta Especial'));
    await tester.pumpAndSettle();
    expect(find.text('Ver receta completa'), findsOneWidget);
    expect(find.text('Editar'), findsOneWidget);
    expect(find.text('Eliminar'), findsOneWidget);
  });
}
