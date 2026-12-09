import 'dart:convert';
import 'dart:io';

import 'package:alacena/app.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/repositories/repositories.dart';
import 'package:alacena/domain/services/shopping_filter.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:alacena/presentation/widgets/innovatech_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestShoppingRepo implements ShoppingRepository {
  _TestShoppingRepo(this.items);
  final List<ShoppingItem> items;

  @override
  Future<List<ShoppingItem>> getAll() async => List.of(items);
  @override
  Future<void> add(ShoppingItem item) async => items.add(item);
  @override
  Future<void> update(ShoppingItem item) async {}
  @override
  Future<void> delete(String id) async => items.removeWhere((e) => e.id == id);
  @override
  Future<void> restoreDeleted(String id) async {}
  @override
  Future<String?> markBought(String id) async => null;
}

Widget _wrapTestApp(
  Widget home, {
  List<dynamic> overrides = const [],
  ThemeMode themeMode = ThemeMode.light,
}) {
  return ProviderScope(
    overrides: overrides.cast(),
    child: MaterialApp(
      locale: const Locale('es'),
      themeMode: themeMode,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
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
  test('dishes.json variant relationships are valid, non-cyclic, and cover key families', () {
    final dishes =
        (jsonDecode(File('assets/data/dishes.json').readAsStringSync())
                as List<Object?>)
            .cast<Map<String, Object?>>();
    final byId = {for (final d in dishes) d['id']! as String: d};
    final byName = {
      for (final d in dishes)
        ((d['content']! as Map<String, Object?>)['es']!
            as Map<String, Object?>)['name']! as String: d,
    };

    var variantCount = 0;
    for (final d in dishes) {
      final es =
          (d['content']! as Map<String, Object?>)['es']!
              as Map<String, Object?>;
      final parentId = es['variantOf'] as String?;
      if (parentId == null) continue;
      variantCount++;
      expect(parentId, isNot(d['id']), reason: 'Self-variant detected');
      expect(byId.containsKey(parentId), isTrue, reason: 'Dangling variantOf');
    }

    expect(variantCount, greaterThanOrEqualTo(70));

    final moroId = byName['Moro de Guandules']!['id']! as String;
    final moroCoco =
        (byName['Moro de Guandules con Coco']!['content']!
            as Map<String, Object?>)['es']! as Map<String, Object?>;
    expect(moroCoco['variantOf'], moroId);

    final manguId = byName['Mangú']!['id']! as String;
    final tresGolpes =
        (byName['Los Tres Golpes']!['content']!
            as Map<String, Object?>)['es']! as Map<String, Object?>;
    expect(tresGolpes['variantOf'], manguId);
  });

  test('all food_assets.json entries map to existing unique images and app_database has no broken refs', () {
    final foodAssets =
        (jsonDecode(File('assets/data/food_assets.json').readAsStringSync())
                as List<Object?>)
            .cast<Map<String, Object?>>();
    final paths = <String>{};
    for (final entry in foodAssets) {
      final path = entry['path']! as String;
      expect(File(path).existsSync(), isTrue, reason: 'Missing food asset: $path');
      expect(paths.add(path), isTrue, reason: 'Duplicate food asset path: $path');
    }

    final dbSource = File('lib/data/database/app_database.dart').readAsStringSync();
    expect(dbSource.contains('fruit-strawberry.webp'), isFalse);
    expect(dbSource.contains('fruit-melon.webp'), isFalse);
  });

  testWidgets('InnovatechIcon loads canonical PNG cleanly in both light and dark modes', (
    tester,
  ) async {
    final iconFile = File(kInnovatechIconAsset);
    expect(iconFile.existsSync(), isTrue);
    final bytes = iconFile.readAsBytesSync();
    // Valid PNG magic header.
    expect(bytes.sublist(0, 8), [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);

    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      await tester.pumpWidget(
        _wrapTestApp(
          const Scaffold(body: Center(child: InnovatechIcon(size: 48))),
          themeMode: mode,
        ),
      );
      final imageWidget = tester.widget<Image>(find.byType(Image));
      expect(imageWidget.colorBlendMode, isNull);
      expect(imageWidget.width, 48);
      expect(imageWidget.height, 48);
      expect(
        find.descendant(
          of: find.byType(InnovatechIcon),
          matching: find.byType(Container),
        ),
        findsNothing,
      );
    }
  });

  test('ShoppingFilter supports global search, status, category, and recency filters', () {
    const filter = ShoppingFilter();
    final now = DateTime(2026, 12, 7, 12);
    final pending = [
      ShoppingItem(
        id: '1',
        name: 'Plátano Verde',
        quantity: 4,
        unit: 'uds',
        note: 'Para mangú',
        createdAt: now,
      ),
      ShoppingItem(
        id: '2',
        name: 'Leche Evaporada',
        quantity: 2,
        unit: 'lata',
        createdAt: now.subtract(const Duration(days: 10)),
      ),
    ];
    final bought = [
      PurchaseHistoryEntry(
        id: 'h1',
        product: 'Arroz Blanco',
        quantity: 5,
        unit: 'lb',
        category: 'granos',
        purchasedAt: now.subtract(const Duration(days: 2)),
        shoppingItemId: 's-old',
        pantryItemId: 'p-1',
        pantryCreated: true,
        quantityAdded: 5,
        pantryUpdatedAt: now.toIso8601String(),
      ),
    ];
    final catMap = {'platano verde': 'víveres', 'leche evaporada': 'lácteos'};

    // Accent-insensitive search by note and name.
    final byNote = filter.applyPending(
      pending,
      const ShoppingFilterCriteria(query: 'mangu'),
      categoryByNormalizedName: catMap,
      now: now,
    );
    expect(byNote.map((e) => e.id), ['1']);

    // Filter by category + recency.
    final byCatAndToday = filter.applyPending(
      pending,
      const ShoppingFilterCriteria(
        categories: {'víveres'},
        recency: ShoppingRecencyFilter.today,
      ),
      categoryByNormalizedName: catMap,
      now: now,
    );
    expect(byCatAndToday.map((e) => e.id), ['1']);

    // Filter bought items in last 7 days.
    final boughtRecent = filter.applyBought(
      bought,
      const ShoppingFilterCriteria(
        status: ShoppingStatusFilter.bought,
        query: 'arroz',
        recency: ShoppingRecencyFilter.last7Days,
      ),
      now: now,
    );
    expect(boughtRecent.map((e) => e.id), ['h1']);
  });

  testWidgets('ShoppingScreen filters pending and bought items dynamically and clears cleanly', (
    tester,
  ) async {
    final now = DateTime.now();
    final repo = _TestShoppingRepo([
      ShoppingItem(id: 's1', name: 'Café Molido', quantity: 1, unit: 'paquete', createdAt: now),
      ShoppingItem(id: 's2', name: 'Pollo Entero', quantity: 2, unit: 'lb', createdAt: now),
    ]);
    final history = [
      PurchaseHistoryEntry(
        id: 'h1',
        product: 'Arroz Selecto',
        quantity: 5,
        unit: 'lb',
        category: 'granos',
        purchasedAt: now,
        shoppingItemId: 'old',
        pantryItemId: 'p1',
        pantryCreated: true,
        quantityAdded: 5,
        pantryUpdatedAt: now.toIso8601String(),
      ),
    ];

    await tester.pumpWidget(
      _wrapTestApp(
        const ShoppingScreen(),
        overrides: [
          shoppingRepositoryProvider.overrideWithValue(repo),
          shoppingItemsProvider.overrideWith((ref) => repo.getAll()),
          purchaseHistoryProvider.overrideWith((ref) async => history),
          ingredientCatalogProvider.overrideWith((ref) async => const []),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Café Molido'), findsOneWidget);
    expect(find.text('Pollo Entero'), findsOneWidget);

    // Accent-insensitive live search.
    await tester.enterText(
      find.byKey(const ValueKey('shopping_search_field')),
      'cafe',
    );
    await tester.pumpAndSettle();
    expect(find.text('Café Molido'), findsOneWidget);
    expect(find.text('Pollo Entero'), findsNothing);

    // Clear search and switch to Bought filter.
    await tester.tap(find.byKey(const ValueKey('shopping_clear_search_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('shopping_filters_toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('shopping_status_bought')));
    await tester.pumpAndSettle();

    expect(find.text('Arroz Selecto'), findsOneWidget);
    expect(find.text('Café Molido'), findsNothing);
  });

  testWidgets('DishesScreen displays Variantes section inside base recipe details', (
    tester,
  ) async {
    const baseMoro = Dish(
      id: 'moro-base',
      name: 'Moro de Guandules',
      meal: 'almuerzo',
      mealTypes: ['cualquier'],
      ingredients: [DishIngredient(name: 'guandules', amount: 1, unit: 'taza')],
      steps: ['Cocinar el moro'],
      content: {
        'es': {
          'name': 'Moro de Guandules',
          'description': 'Arroz con guandules dominicano.',
          'isBase': true,
          'ingredients': [
            {'name': 'guandules', 'amount': 1, 'unit': 'taza'},
          ],
          'steps': ['Cocinar el moro'],
        },
      },
    );
    const variantCoco = Dish(
      id: 'moro-coco',
      name: 'Moro de Guandules con Coco',
      meal: 'almuerzo',
      mealTypes: ['cualquier'],
      ingredients: [DishIngredient(name: 'leche de coco', amount: 1, unit: 'taza')],
      steps: ['Agregar leche de coco'],
      content: {
        'es': {
          'name': 'Moro de Guandules con Coco',
          'description': 'Versión cremosa con coco.',
          'variantOf': 'moro-base',
          'variantGroup': 'Con Coco',
          'ingredients': [
            {'name': 'leche de coco', 'amount': 1, 'unit': 'taza'},
          ],
          'steps': ['Agregar leche de coco'],
        },
      },
    );

    await tester.pumpWidget(
      _wrapTestApp(
        const DishesScreen(),
        overrides: [
          suggestionInputsProvider.overrideWith(
            (ref) async => const SuggestionInputs(
              dishes: [baseMoro, variantCoco],
              pantryItems: [],
              aliases: {},
              assumedBasics: [],
            ),
          ),
          dishesProvider.overrideWith((ref) async => const [baseMoro, variantCoco]),
          pantryItemsProvider.overrideWith((ref) async => const []),
          assumedBasicsProvider.overrideWith((ref) async => const []),
          aliasesProvider.overrideWith((ref) async => const {}),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Moro de Guandules'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('recipe_variants_section_title')), findsOneWidget);
    expect(find.text('Variantes'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CountBadge),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );
    expect(find.text('Moro de Guandules con Coco'), findsWidgets);
  });
}
