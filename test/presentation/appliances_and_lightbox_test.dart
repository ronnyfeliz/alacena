import 'dart:convert';
import 'dart:io';

import 'package:alacena/app.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/models/appliance_models.dart';
import 'package:alacena/domain/repositories/repositories.dart';
import 'package:alacena/domain/services/appliance_engine.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:alacena/presentation/screens/appliances_screen.dart';
import 'package:alacena/presentation/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockShoppingRepo implements ShoppingRepository {
  _MockShoppingRepo(this.items);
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
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(AppToast.dismiss);

  test('every dish and drink in dishes.json has an existing non-placeholder photograph', () {
    final dishes =
        (jsonDecode(File('assets/data/dishes.json').readAsStringSync())
                as List<Object?>)
            .cast<Map<String, Object?>>();
    expect(dishes, isNotEmpty);
    for (final d in dishes) {
      final img = (d['image'] as String? ?? '').trim();
      expect(img, isNotEmpty, reason: 'Dish ${d['id']} missing image');
      final file = File(img);
      expect(file.existsSync(), isTrue, reason: 'Missing file: $img');
      expect(file.lengthSync(), greaterThan(1000), reason: 'Tiny file: $img');
    }
  });

  test('ApplianceEngine matches equipment, avoids recommending blocked dishes, and builds Completa Tu Cocina', () {
    const engine = ApplianceEngine();
    const airFryerTostones = Dish(
      id: 'd-af',
      name: 'Tostones en Freidora de Aire',
      meal: 'bocadillo',
      ingredients: [DishIngredient(name: 'plátano verde')],
      steps: ['Cocinar en freidora de aire por 12 minutos.'],
    );
    const chinolaShake = Dish(
      id: 'd-bl',
      name: 'Batida de Chinola',
      meal: 'bebida',
      ingredients: [DishIngredient(name: 'chinola')],
      steps: ['Licuar la chinola con leche y hielo.'],
    );
    const habichuelas = Dish(
      id: 'd-pc',
      name: 'Habichuelas Guisadas',
      meal: 'almuerzo',
      ingredients: [DishIngredient(name: 'habichuelas rojas')],
      steps: ['Hervir y guisar hasta ablandar.'],
    );

    // User owns only blender: air fryer recipe is marked as requiring missing equipment.
    final afEval = engine.evaluateDish(airFryerTostones, const {'blender'});
    expect(afEval.requiresMissingEquipment, isTrue);

    // Habichuelas benefits from pressure cooker but is NOT strictly blocked (alternative stove method).
    final habEval = engine.evaluateDish(habichuelas, const {'blender'});
    expect(habEval.requiresMissingEquipment, isFalse);

    // Recommendations for owned blender should include Batida de Chinola and exclude Air Fryer Tostones.
    final ranked = [
      const DishMatch(
        dish: airFryerTostones,
        available: {'platano verde'},
        missing: {},
        percent: 100,
      ),
      const DishMatch(
        dish: chinolaShake,
        available: {'chinola'},
        missing: {},
        percent: 100,
      ),
    ];
    final recs = engine.recommendForOwnedAppliances(ranked, const {'blender'});
    expect(recs.map((m) => m.dish.id), ['d-bl']);

    // Completa Tu Cocina excludes owned blender and separates tiers.
    final missing = engine.buildCompleteYourKitchen(
      const [airFryerTostones, chinolaShake, habichuelas],
      const {'blender'},
    );
    expect(missing.any((r) => r.appliance.id == 'blender'), isFalse);
    expect(
      missing.map((r) => r.appliance.tier).toSet(),
      containsAll(ApplianceTier.values),
    );
  });

  testWidgets('AppliancesScreen registers, lists, and evaluates missing appliances', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapApp(
        const AppliancesScreen(),
        overrides: [
          dishesProvider.overrideWith((ref) async => const []),
          suggestionInputsProvider.overrideWith(
            (ref) async => const SuggestionInputs(
              dishes: [],
              pantryItems: [],
              aliases: {},
              assumedBasics: [],
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Switch to Catalog tab and add Blender.
    await tester.tap(find.byKey(const ValueKey('appliances_catalog_tab')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('add_appliance_blender')));
    await tester.pumpAndSettle();

    // Switch to My Kitchen tab: Blender is registered without duplicates.
    await tester.tap(find.byKey(const ValueKey('my_appliances_tab')));
    await tester.pumpAndSettle();
    expect(find.text('Licuadora'), findsOneWidget);

    // Switch to Completa Tu Cocina tab: shows tiered missing appliances.
    await tester.tap(find.byKey(const ValueKey('complete_kitchen_tab')));
    await tester.pumpAndSettle();
    expect(find.text('Esenciales'), findsOneWidget);
    expect(find.text('Licuadora'), findsNothing);
  });

  testWidgets('ShoppingScreen resolves catalog food photo and opens Lightbox dismissible via Escape', (
    tester,
  ) async {
    final repo = _MockShoppingRepo([
      const ShoppingItem(id: 's1', name: 'Aguacate', quantity: 2, unit: 'uds'),
    ]);
    await tester.pumpWidget(
      _wrapApp(
        const ShoppingScreen(),
        overrides: [
          shoppingRepositoryProvider.overrideWithValue(repo),
          shoppingItemsProvider.overrideWith((ref) => repo.getAll()),
          purchaseHistoryProvider.overrideWith((ref) async => const []),
          ingredientCatalogProvider.overrideWith(
            (ref) async => const [
              CatalogIngredient(
                id: 'ing-avocado',
                name: 'Aguacate',
                category: 'víveres',
                defaultUnit: 'uds',
                source: 'seed',
                imageAsset: 'assets/food/fruits/tropical/fruit-avocado.jpg',
              ),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    // Tapping the photo opens the centralized lightbox.
    await tester.tap(find.byKey(const ValueKey('shopping_item_photo_s1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('image_viewer_backdrop')), findsOneWidget);

    // Pressing Escape on desktop closes the lightbox cleanly.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('image_viewer_backdrop')), findsNothing);
  });
}
