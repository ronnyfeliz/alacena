import 'dart:convert';
import 'dart:io';

import 'package:alacena/app.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/models/appliance_models.dart';
import 'package:alacena/domain/repositories/repositories.dart';
import 'package:alacena/domain/services/appliance_engine.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:alacena/presentation/providers/appliance_providers.dart';
import 'package:alacena/presentation/screens/appliances_screen.dart';
import 'package:alacena/presentation/screens/recipe_editor_screen.dart';
import 'package:alacena/presentation/widgets/app_dialogs.dart';
import 'package:alacena/presentation/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestPantryRepo implements PantryRepository {
  _TestPantryRepo([List<PantryItem>? initial]) : items = List.of(initial ?? []);
  final List<PantryItem> items;
  bool throwOnSave = false;

  @override
  Future<List<PantryItem>> getAll() async => List.of(items);

  @override
  Future<void> save(PantryItem item) async {
    if (throwOnSave) throw Exception('Simulated pantry failure');
    items.removeWhere((e) => e.id == item.id);
    items.add(item);
  }

  @override
  Future<void> delete(String id) async => items.removeWhere((e) => e.id == id);

  @override
  Future<void> restoreDeleted(String id) async {}
}

class _TestShoppingRepo implements ShoppingRepository {
  _TestShoppingRepo([List<ShoppingItem>? initial])
    : items = List.of(initial ?? []);
  final List<ShoppingItem> items;
  bool throwOnAdd = false;
  bool throwOnMarkBought = false;
  final List<String> boughtIds = [];

  @override
  Future<List<ShoppingItem>> getAll() async => List.of(items);

  @override
  Future<void> add(ShoppingItem item) async {
    if (throwOnAdd) throw Exception('Simulated shopping add failure');
    items.add(item);
  }

  @override
  Future<void> update(ShoppingItem item) async {}

  @override
  Future<String?> markBought(String id) async {
    if (throwOnMarkBought) throw Exception('Simulated markBought failure');
    boughtIds.add(id);
    items.removeWhere((e) => e.id == id);
    return 'hist-$id';
  }

  @override
  Future<void> delete(String id) async => items.removeWhere((e) => e.id == id);

  @override
  Future<void> restoreDeleted(String id) async {}
}

class _TestHistoryRepo implements PurchaseHistoryRepository {
  _TestHistoryRepo([List<PurchaseHistoryEntry>? initial])
    : entries = List.of(initial ?? []);
  final List<PurchaseHistoryEntry> entries;

  @override
  Future<List<PurchaseHistoryEntry>> getAll() async => List.of(entries);

  @override
  Future<void> reversePurchase(String id) async {}

  @override
  Future<void> delete(String id) async => entries.removeWhere((e) => e.id == id);

  @override
  Future<void> clearAll() async => entries.clear();
}

class _TestDishRepo implements DishRepository {
  _TestDishRepo({List<Dish>? initialDishes, this.throwOnSave = false})
    : dishes = List.of(initialDishes ?? []);

  final List<Dish> dishes;
  bool throwOnSave;
  final CatalogIngredient tomato = const CatalogIngredient(
    id: 'tomato',
    name: 'tomate',
    category: 'víveres',
    defaultUnit: 'unidad',
    source: 'seed',
    translations: {'en': 'tomato'},
  );

  @override
  Future<List<Dish>> getAll() async => List.of(dishes);

  @override
  Future<Map<String, String>> getAliases() async => const {};

  @override
  Future<List<AssumedBasic>> getAssumedBasics() async => const [];

  @override
  Future<void> setAssumedBasic(String ingredientId, bool enabled) async {}

  @override
  Future<List<CatalogIngredient>> getIngredientCatalog() async => [tomato];

  @override
  Future<List<CatalogIngredient>> findIngredientMatches(String query) async => [
    tomato,
  ];

  @override
  Future<List<CatalogIngredient>> findSimilarIngredients(String query) async =>
      const [];

  @override
  Future<CatalogIngredient> createUserIngredient({
    required String name,
    required String category,
    required String defaultUnit,
    List<String> aliases = const [],
  }) async => CatalogIngredient(
    id: name,
    name: name,
    category: category,
    defaultUnit: defaultUnit,
    source: 'user',
  );

  @override
  Future<void> saveUserRecipe(Dish recipe) async {
    if (throwOnSave) throw Exception('Simulated recipe save failure');
    dishes.removeWhere((e) => e.id == recipe.id);
    dishes.add(recipe);
  }

  @override
  Future<void> deleteUserRecipe(String id) async =>
      dishes.removeWhere((e) => e.id == id);

  @override
  Future<void> restoreUserRecipe(String id) async {}

  @override
  Future<void> setDishFavorite(String id, bool isFavorite) async {}
}

Widget _wrapApp(
  Widget home, {
  List<dynamic> overrides = const [],
  Locale locale = const Locale('es'),
}) {
  return ProviderScope(
    key: UniqueKey(),
    overrides: overrides.cast(),
    child: MaterialApp(
      locale: locale,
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

BoxDecoration? _findToastDecoration(WidgetTester tester, Color expectedColor) {
  final finder = find.byWidgetPredicate(
    (w) =>
        w is DecoratedBox &&
        w.decoration is BoxDecoration &&
        (w.decoration as BoxDecoration).color == expectedColor,
  );
  if (finder.evaluate().isEmpty) return null;
  return (tester.widget<DecoratedBox>(finder.first).decoration
      as BoxDecoration);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(AppToast.dismiss);

  group('Phase 3 - Electrodomesticos, Freezer y Bebedero', () {
    test('Freezer and Bebedero assets, metadata, and ApplianceEngine support', () {
      final freezer = kKitchenAppliancesById['freezer'];
      final bebedero = kKitchenAppliancesById['water_dispenser'];
      expect(freezer, isNotNull);
      expect(bebedero, isNotNull);
      expect(freezer!.localizedName('es'), 'Freezer');
      expect(freezer.localizedCategory('es'), 'Refrigeración');
      expect(bebedero!.localizedName('es'), 'Bebedero');
      expect(bebedero.localizedCategory('es'), 'Electrodomésticos de agua');

      for (final asset in [freezer.photoAsset, bebedero.photoAsset]) {
        final file = File(asset);
        expect(file.existsSync(), isTrue, reason: 'Missing $asset');
        expect(file.lengthSync(), greaterThan(5000), reason: 'Too small: $asset');
      }

      const engine = ApplianceEngine();
      const iceDish = Dish(
        id: 'd-freezer',
        name: 'Helado Casero en Freezer',
        meal: 'postre',
        ingredients: [DishIngredient(name: 'leche'), DishIngredient(name: 'fruta')],
        steps: ['Llevar al freezer por 4 horas hasta congelar.'],
      );
      const waterDish = Dish(
        id: 'd-water',
        name: 'Limonada de Bebedero',
        meal: 'bebida',
        ingredients: [DishIngredient(name: 'limon')],
        steps: ['Servir agua fria del bebedero con limon.'],
      );

      final blocked = engine.evaluateDish(iceDish, const <String>{});
      expect(blocked.hasAnyRequirement, isTrue);
      expect(blocked.missingAppliances.map((a) => a.id), contains('freezer'));
      expect(blocked.requiresMissingEquipment, isFalse);

      final unlocked = engine.evaluateDish(iceDish, const {'freezer'});
      expect(unlocked.isEasyWithOwnedEquipment, isTrue);

      final drinkEval = engine.evaluateDish(waterDish, const {'water_dispenser'});
      expect(drinkEval.ownedMatches.map((a) => a.id), contains('water_dispenser'));
    });

    testWidgets(
      'AppliancesScreen tab never truncates Completa Tu Cocina, enforces delete dialog, and manages Freezer/Bebedero',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        SharedPreferences.setMockInitialValues({
          kUserAppliancesPrefsKey: jsonEncode([
            const UserAppliance(applianceId: 'blender').toJson(),
          ]),
        });

        await tester.pumpWidget(
          _wrapApp(
            const AppliancesScreen(),
            overrides: [
              pantryRepositoryProvider.overrideWithValue(_TestPantryRepo()),
              dishRepositoryProvider.overrideWithValue(_TestDishRepo()),
            ],
          ),
        );
        await tester.pumpAndSettle();

        // Tab label must render full text without truncation even at 360px.
        final tabTextFinder = find.text('Completa Tu Cocina');
        expect(tabTextFinder, findsOneWidget);
        final tabTextWidget = tester.widget<Text>(tabTextFinder);
        expect(tabTextWidget.softWrap, isFalse);
        expect(tabTextWidget.overflow, TextOverflow.visible);
        expect(tester.takeException(), isNull);

        // Blender is currently owned.
        expect(find.text('Licuadora'), findsWidgets);

        // Tap delete icon -> must NOT delete immediately; shows required dialog.
        await tester.tap(find.byKey(const ValueKey('delete_appliance_blender')));
        await tester.pumpAndSettle();

        expect(find.text('¿Eliminar electrodoméstico?'), findsOneWidget);
        expect(
          find.text(
            '¿Estás seguro de que deseas eliminar este electrodoméstico? Esta acción podría afectar la información asociada.',
          ),
          findsOneWidget,
        );
        expect(find.text('Cancelar'), findsOneWidget);
        expect(find.text('Eliminar'), findsOneWidget);

        // Tapping outside barrier on destructive dialog must not confirm or close.
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(find.text('¿Eliminar electrodoméstico?'), findsOneWidget);

        // Cancel preserves the appliance completely.
        await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('delete_appliance_blender')), findsOneWidget);

        // Re-open delete confirmation and confirm -> removes blender.
        await tester.tap(find.byKey(const ValueKey('delete_appliance_blender')));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('delete_appliance_blender')), findsNothing);

        // Switch to Catalog tab and add both Freezer and Bebedero.
        final catalogTab = find.byKey(const ValueKey('appliances_catalog_tab'));
        await tester.ensureVisible(catalogTab);
        await tester.tap(catalogTab);
        await tester.pumpAndSettle();

        final searchField = find.byKey(
          const ValueKey('appliances_search_field'),
        );
        await tester.enterText(searchField, 'Freezer');
        await tester.pumpAndSettle();
        expect(find.text('Freezer'), findsWidgets);
        final addFreezer = find.byKey(const ValueKey('add_appliance_freezer'));
        await tester.ensureVisible(addFreezer);
        await tester.tap(addFreezer);
        await tester.pumpAndSettle();

        await tester.enterText(searchField, 'Bebedero');
        await tester.pumpAndSettle();
        expect(find.text('Bebedero'), findsWidgets);
        final addBebedero = find.byKey(
          const ValueKey('add_appliance_water_dispenser'),
        );
        await tester.ensureVisible(addBebedero);
        await tester.tap(addBebedero);
        await tester.pumpAndSettle();

        // Both persisted cleanly and appear in Mis Electrodomésticos.
        final myTab = find.byKey(const ValueKey('my_appliances_tab'));
        await tester.ensureVisible(myTab);
        await tester.tap(myTab);
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('delete_appliance_freezer')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('delete_appliance_water_dispenser')),
          findsOneWidget,
        );

        final prefs = await SharedPreferences.getInstance();
        final savedRaw = prefs.getString(kUserAppliancesPrefsKey) ?? '[]';
        expect(savedRaw, contains('freezer'));
        expect(savedRaw, contains('water_dispenser'));
      },
    );
  });

  group('Phase 3 - Global Dialogs & Green Success Toasts', () {
    testWidgets('showAppConfirmDialog variants & green/error AppToast rendering', (
      tester,
    ) async {
      bool? lastResult;
      await tester.pumpWidget(
        _wrapApp(
          Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  FilledButton.icon(
                    onPressed: () async {
                      lastResult = await showAppConfirmDialog(
                        context,
                        title: 'Confirmar prueba',
                        message: 'Mensaje de prueba',
                        cancelLabel: 'Cancelar',
                        confirmLabel: 'Confirmar',
                        variant: AppDialogVariant.destructive,
                      );
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Open Confirm'),
                  ),
                  FilledButton.icon(
                    onPressed: () => AppToast.show(
                      context,
                      message: 'Producto agregado correctamente a Compras',
                      type: AppToastType.success,
                    ),
                    icon: const Icon(Icons.check),
                    label: const Text('Green Toast'),
                  ),
                  FilledButton.icon(
                    onPressed: () => AppToast.show(
                      context,
                      message: 'Fallo al guardar',
                      type: AppToastType.error,
                    ),
                    icon: const Icon(Icons.error_outline),
                    label: const Text('Error Toast'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Destructive confirm dialog
      await tester.tap(find.text('Open Confirm'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.text('Confirmar prueba'), findsOneWidget);

      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(lastResult, isTrue);

      // Green toast renders genuine green #236E44 and check icon
      await tester.tap(find.text('Green Toast'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(
        find.text('Producto agregado correctamente a Compras'),
        findsOneWidget,
      );
      final greenDeco = _findToastDecoration(tester, const Color(0xFF236E44));
      expect(greenDeco, isNotNull);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

      // Error toast renders red error #8E1B1B
      await tester.tap(find.text('Error Toast'));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Fallo al guardar'), findsOneWidget);
      final errorDeco = _findToastDecoration(tester, const Color(0xFF8E1B1B));
      expect(errorDeco, isNotNull);
      expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    });

    testWidgets(
      'Shopping mark-bought shows green toast on success and error toast on failure',
      (tester) async {
        final repo = _TestShoppingRepo([
          ShoppingItem(
            id: 's1',
            name: 'Leche Evaporada',
            quantity: 2,
            unit: 'lata',
            createdAt: DateTime(2026, 12, 8),
          ),
        ]);

        await tester.pumpWidget(
          _wrapApp(
            const ShoppingScreen(),
            overrides: [
              shoppingRepositoryProvider.overrideWithValue(repo),
              pantryRepositoryProvider.overrideWithValue(_TestPantryRepo()),
              purchaseHistoryRepositoryProvider.overrideWithValue(
                _TestHistoryRepo(),
              ),
              dishRepositoryProvider.overrideWithValue(_TestDishRepo()),
            ],
          ),
        );
        await tester.pumpAndSettle();

        // First trigger error on markBought -> must show error toast, never green
        repo.throwOnMarkBought = true;
        await tester.tap(find.byIcon(Icons.check_circle_outline).first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));
        expect(_findToastDecoration(tester, const Color(0xFF8E1B1B)), isNotNull);
        expect(_findToastDecoration(tester, const Color(0xFF236E44)), isNull);
        AppToast.dismiss();

        // Recover and confirm markBought -> shows green toast & exact text
        repo.throwOnMarkBought = false;
        await tester.tap(find.byIcon(Icons.check_circle_outline).first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));
        expect(find.text('Artículo marcado como comprado'), findsOneWidget);
        expect(_findToastDecoration(tester, const Color(0xFF236E44)), isNotNull);
      },
    );

    testWidgets(
      'Dishes detail missing-add shows green Faltantes toast on success and error on failure',
      (tester) async {
        final shoppingRepo = _TestShoppingRepo();
        final dishRepo = _TestDishRepo(
          initialDishes: const [
            Dish(
              id: 'dish-1',
              name: 'Ensalada Fresca',
              meal: 'almuerzo',
              category: 'Almuerzos',
              ingredients: [
                DishIngredient(name: 'tomate'),
                DishIngredient(name: 'aguacate'),
              ],
              steps: ['Cortar y mezclar.'],
            ),
          ],
        );

        await tester.pumpWidget(
          _wrapApp(
            const DishesScreen(),
            overrides: [
              dishRepositoryProvider.overrideWithValue(dishRepo),
              pantryRepositoryProvider.overrideWithValue(_TestPantryRepo()),
              shoppingRepositoryProvider.overrideWithValue(shoppingRepo),
            ],
          ),
        );
        await tester.pumpAndSettle();

        // Open dish detail
        await tester.tap(find.text('Ensalada Fresca'));
        await tester.pumpAndSettle();

        // Error case: must show error toast, NOT green missing-added toast
        shoppingRepo.throwOnAdd = true;
        final addMissingBtn = find.text('Agregar faltantes a mi lista');
        await tester.ensureVisible(addMissingBtn);
        await tester.tap(addMissingBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));
        expect(_findToastDecoration(tester, const Color(0xFF8E1B1B)), isNotNull);
        expect(find.text('Faltantes agregados a mi lista'), findsNothing);
        AppToast.dismiss();

        // Success case: adds items and displays green toast
        shoppingRepo.throwOnAdd = false;
        await tester.tap(addMissingBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 150));
        expect(find.text('Faltantes agregados a mi lista'), findsOneWidget);
        expect(_findToastDecoration(tester, const Color(0xFF236E44)), isNotNull);
        expect(shoppingRepo.items.length, greaterThanOrEqualTo(2));
      },
    );
  });

  group('Phase 3 - Redesigned Screens & Responsive Layouts', () {
    testWidgets(
      'PurchaseHistory, Dishes, AiDisclosure, AboutAlacena, Settings render cleanly on mobile and desktop',
      (tester) async {
        final now = DateTime.now();
        final historyRepo = _TestHistoryRepo([
          PurchaseHistoryEntry(
            id: 'h-today',
            product: 'Mangú Verde',
            quantity: 3,
            unit: 'unidad',
            category: 'víveres',
            note: 'Para desayuno',
            purchasedAt: now,
            shoppingItemId: 's1',
            pantryItemId: 'p1',
            pantryCreated: true,
            quantityAdded: 3,
            pantryUpdatedAt: now.toIso8601String(),
          ),
          PurchaseHistoryEntry(
            id: 'h-old',
            product: 'Avena Molida',
            quantity: 1,
            unit: 'paquete',
            category: 'granos',
            purchasedAt: now.subtract(const Duration(days: 14)),
            shoppingItemId: 's2',
            pantryItemId: 'p2',
            pantryCreated: true,
            quantityAdded: 1,
            pantryUpdatedAt: now.toIso8601String(),
          ),
        ]);

        for (final viewport in const [Size(360, 800), Size(1280, 800)]) {
          tester.view.physicalSize = viewport;
          tester.view.devicePixelRatio = 1.0;

          // PurchaseHistoryScreen
          await tester.pumpWidget(
            _wrapApp(
              const PurchaseHistoryScreen(),
              overrides: [
                purchaseHistoryRepositoryProvider.overrideWithValue(historyRepo),
              ],
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('Todos'), findsOneWidget);
          expect(find.text('Hoy'), findsOneWidget);
          expect(find.text('Esta semana'), findsOneWidget);
          expect(find.text('Este mes'), findsOneWidget);
          expect(find.byType(CountBadge), findsWidgets);
          expect(find.text('Para desayuno'), findsOneWidget);
          expect(tester.takeException(), isNull);

          // Test Hoy period filter
          await tester.tap(find.text('Hoy'));
          await tester.pumpAndSettle();
          expect(find.text('Mangú Verde'), findsOneWidget);
          expect(find.text('Avena Molida'), findsNothing);

          // DishesScreen (3 switch toggles + structured card + readiness pills)
          await tester.pumpWidget(
            _wrapApp(
              const DishesScreen(),
              overrides: [
                dishRepositoryProvider.overrideWithValue(
                  _TestDishRepo(
                    initialDishes: const [
                      Dish(
                        id: 'd1',
                        name: 'Mangú con Huevo',
                        meal: 'desayuno',
                        category: 'Desayunos',
                        ingredients: [DishIngredient(name: 'platano')],
                        steps: ['Hervir y majar.'],
                      ),
                    ],
                  ),
                ),
                pantryRepositoryProvider.overrideWithValue(_TestPantryRepo()),
                shoppingRepositoryProvider.overrideWithValue(
                  _TestShoppingRepo(),
                ),
              ],
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(Switch), findsNWidgets(3));
          expect(find.text('Mangú con Huevo'), findsOneWidget);
          expect(tester.takeException(), isNull);

          // AiDisclosureScreen (offline / real engines / no invented limits)
          await tester.pumpWidget(_wrapApp(const AiDisclosureScreen()));
          await tester.pumpAndSettle();
          expect(find.text('100% Local · Sin conexión'), findsOneWidget);
          expect(find.text('Motores inteligentes activos'), findsOneWidget);
          await tester.scrollUntilVisible(
            find.text('Notificaciones inteligentes'),
            200,
          );
          expect(find.text('Activo'), findsWidgets);
          expect(tester.takeException(), isNull);

          // AboutAlacenaScreen (complete version & build metadata card next to Versión info)
          await tester.pumpWidget(_wrapApp(const AboutAlacenaScreen()));
          await tester.pumpAndSettle();
          await tester.scrollUntilVisible(
            find.text('net.innovatech.alacena'),
            250,
          );
          expect(
            find.byKey(const ValueKey('about_version_grid_card')),
            findsOneWidget,
          );
          expect(find.text('net.innovatech.alacena'), findsOneWidget);
          expect(find.text('v1.0.0'), findsOneWidget);
          expect(find.text('#1'), findsOneWidget);
          expect(tester.takeException(), isNull);

          // SettingsScreen (uniform 38x38 icon badge containers)
          await tester.pumpWidget(
            _wrapApp(
              const SettingsScreen(),
              overrides: [
                dishRepositoryProvider.overrideWithValue(_TestDishRepo()),
              ],
            ),
          );
          await tester.pumpAndSettle();
          final iconContainers = find.byWidgetPredicate((w) {
            if (w is! Container) return false;
            final deco = w.decoration;
            final constraints = w.constraints;
            return deco is BoxDecoration &&
                deco.borderRadius == BorderRadius.circular(10) &&
                constraints != null &&
                constraints.minWidth == 38 &&
                constraints.minHeight == 38;
          });
          expect(iconContainers, findsAtLeastNWidgets(5));
          expect(tester.takeException(), isNull);
        }

        tester.view.resetPhysicalSize();
      },
    );

    testWidgets(
      'RecipeEditorScreen organizes grouped cards and preserves data on save error before green success save',
      (tester) async {
        final dishRepo = _TestDishRepo(throwOnSave: true);
        await tester.pumpWidget(
          _wrapApp(
            const RecipeEditorScreen(),
            overrides: [
              dishRepositoryProvider.overrideWithValue(dishRepo),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Información básica'), findsOneWidget);
        expect(find.text('Tiempos, porciones y categoría'), findsOneWidget);

        final name = find.byWidgetPredicate(
          (w) => w is TextField && w.decoration?.labelText == 'Nombre',
        );
        await tester.enterText(name, 'Sancocho Casero');

        final search = find.byWidgetPredicate(
          (w) =>
              w is TextField &&
              w.decoration?.labelText == 'Buscar ingrediente',
        );
        await tester.ensureVisible(search);
        await tester.enterText(search, 'tomate');
        await tester.pump(const Duration(milliseconds: 250));
        final chip = find.byType(ActionChip).first;
        await tester.ensureVisible(chip);
        await tester.tap(chip);
        await tester.pumpAndSettle();

        final step = find.byWidgetPredicate(
          (w) => w is TextField && w.decoration?.hintText == 'Receta',
        );
        await tester.ensureVisible(step);
        await tester.enterText(step, 'Cocinar lentamente hasta espesar.');
        tester.binding.focusManager.primaryFocus?.unfocus();
        await tester.pump();

        // Save fails cleanly: shows error toast & keeps field values intact.
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(_findToastDecoration(tester, const Color(0xFF8E1B1B)), isNotNull);
        expect(find.text('Sancocho Casero'), findsOneWidget);
        AppToast.dismiss();

        // Save succeeds after recovery: stores recipe and shows green toast.
        dishRepo.throwOnSave = false;
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
        expect(dishRepo.dishes.map((d) => d.name), contains('Sancocho Casero'));
        expect(_findToastDecoration(tester, const Color(0xFF236E44)), isNotNull);
      },
    );
  });
}
