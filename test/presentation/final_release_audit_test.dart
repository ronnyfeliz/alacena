import 'dart:io';

import 'package:alacena/app.dart';
import 'package:alacena/core/theme/app_theme.dart';
import 'package:alacena/data/database/app_database.dart';
import 'package:alacena/data/notifications/notification_preferences.dart';
import 'package:alacena/data/repositories/local_repositories.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/models/appliance_models.dart';
import 'package:alacena/domain/repositories/repositories.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/l10n/ext_localizations.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:alacena/presentation/widgets/innovatech_icon.dart';
import 'package:alacena/presentation/widgets/settings_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _InMemoryShoppingRepo implements ShoppingRepository {
  _InMemoryShoppingRepo([List<ShoppingItem>? seed])
    : items = List.of(seed ?? const []);
  final List<ShoppingItem> items;

  @override
  Future<List<ShoppingItem>> getAll() async => List.of(items);

  @override
  Future<void> add(ShoppingItem item) async => items.add(
    item.id.isEmpty
        ? ShoppingItem(
            id: 'shop-${items.length + 1}',
            name: item.name,
            quantity: item.quantity,
            unit: item.unit,
            photoPath: item.photoPath,
            note: item.note,
            ingredientId: item.ingredientId,
            imageAsset: item.imageAsset,
            createdAt: item.createdAt,
          )
        : item,
  );

  @override
  Future<void> update(ShoppingItem item) async {}

  @override
  Future<void> delete(String id) async =>
      items.removeWhere((element) => element.id == id);

  @override
  Future<void> restoreDeleted(String id) async {}

  @override
  Future<String?> markBought(String id) async => null;
}

Widget _wrapTestApp(
  Widget home, {
  List<dynamic> overrides = const [],
  ThemeMode themeMode = ThemeMode.light,
  Locale locale = const Locale('es'),
}) {
  return ProviderScope(
    key: UniqueKey(),
    overrides: overrides.cast(),
    child: MaterialApp(
      locale: locale,
      themeMode: themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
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
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    sqfliteFfiInit();
  });

  test('markBought handles count-unit double sums, floats, and inherits ingredient category', () async {
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: AppDatabase.schemaVersion,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) => AppDatabase.createSchema(db),
      ),
    );
    addTearDown(db.close);
    final appDb = AppDatabase(testDatabase: db);
    await appDb.seedIfNeeded();

    final pantryRepo = LocalPantryRepository(appDb);
    final shoppingRepo = LocalShoppingRepository(appDb);
    final historyRepo = LocalPurchaseHistoryRepository(appDb);
    final dishRepo = LocalDishRepository(appDb);
    final catalog = await dishRepo.getIngredientCatalog();
    final milkCatalog = catalog.firstWhere(
      (c) => c.category.toLowerCase().contains('lact'),
    );

    // Scenario A: existing pantry item + shopping item with count unit ('unidad')
    await pantryRepo.save(
      PantryItem(
        id: 'p-milk',
        ingredientId: milkCatalog.id,
        name: milkCatalog.name,
        category: milkCatalog.category,
        quantity: 2.0,
        unit: 'unidad',
      ),
    );
    await shoppingRepo.add(
      ShoppingItem(
        id: 's-milk',
        ingredientId: milkCatalog.id,
        name: milkCatalog.name,
        quantity: 1.0,
        unit: 'unidad',
      ),
    );
    final historyId1 = await shoppingRepo.markBought('s-milk');
    expect(historyId1, isNotNull);

    var pantry = await pantryRepo.getAll();
    expect(pantry.singleWhere((e) => e.id == 'p-milk').quantity, 3.0);

    // Scenario B: IEEE-754 float sum 0.1 + 0.2 kg must not trip decimal validation
    await pantryRepo.save(
      const PantryItem(
        id: 'p-flour',
        name: 'Harina Audit',
        category: 'otros',
        quantity: 0.1,
        unit: 'kg',
      ),
    );
    await shoppingRepo.add(
      const ShoppingItem(
        id: 's-flour',
        name: 'Harina Audit',
        quantity: 0.2,
        unit: 'kg',
      ),
    );
    await shoppingRepo.markBought('s-flour');
    pantry = await pantryRepo.getAll();
    expect(pantry.singleWhere((e) => e.id == 'p-flour').quantity, 0.3);

    // Scenario C: new item inherits catalog ingredient category instead of 'otros'
    final meatCatalog = catalog.firstWhere(
      (c) => c.category.toLowerCase() == 'carnes',
    );
    await shoppingRepo.add(
      ShoppingItem(
        id: 's-meat',
        ingredientId: meatCatalog.id,
        name: meatCatalog.name,
        quantity: 2,
        unit: 'kg',
      ),
    );
    await shoppingRepo.markBought('s-meat');
    pantry = await pantryRepo.getAll();
    final createdMeat = pantry.firstWhere((e) => e.name == meatCatalog.name);
    expect(createdMeat.category, meatCatalog.category);

    final history = await historyRepo.getAll();
    expect(history.length, greaterThanOrEqualTo(3));
    expect(await shoppingRepo.getAll(), isEmpty);
  });

  testWidgets('QuickCatalogScreen supports direct quick registration into Shopping', (
    tester,
  ) async {
    final shoppingRepo = _InMemoryShoppingRepo();
    const tomato = CatalogIngredient(
      id: 'ing-tomato',
      name: 'Tomate',
      category: 'vegetales',
      defaultUnit: 'unidad',
      source: 'seed',
    );

    await tester.pumpWidget(
      _wrapTestApp(
        const QuickCatalogScreen(initialTarget: QuickCatalogTarget.shopping),
        overrides: [
          shoppingRepositoryProvider.overrideWithValue(shoppingRepo),
          shoppingItemsProvider.overrideWith((ref) => shoppingRepo.getAll()),
          ingredientCatalogProvider.overrideWith((ref) async => const [tomato]),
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

    expect(find.byKey(const ValueKey('quick_catalog_target_switch')), findsOneWidget);
    expect(find.text('Tomate'), findsOneWidget);
    final addCartIcon = find.byIcon(Icons.add_shopping_cart_outlined);
    expect(addCartIcon, findsWidgets);

    await tester.tap(addCartIcon.first);
    await tester.pumpAndSettle();

    expect(shoppingRepo.items, hasLength(1));
    expect(shoppingRepo.items.first.name, 'Tomate');
  });

  testWidgets('DishesScreen global search finds accented dishes and clears with X', (
    tester,
  ) async {
    const toston = Dish(
      id: 'd-toston',
      name: 'Tostón Crujiente',
      meal: 'cena',
      category: 'Bocadillos',
      ingredients: [DishIngredient(name: 'Plátano Verde', amount: 2)],
      steps: [],
      content: {
        'en': {'name': 'Crispy Toston'},
      },
    );
    const smoothie = Dish(
      id: 'd-batida',
      name: 'Batida de Lechoza',
      meal: 'bebida',
      category: 'Bebidas',
      ingredients: [DishIngredient(name: 'Lechoza', amount: 1)],
      steps: [],
      content: {
        'en': {'name': 'Papaya Smoothie'},
      },
    );

    await tester.pumpWidget(
      _wrapTestApp(
        const DishesScreen(),
        overrides: [
          suggestionInputsProvider.overrideWith(
            (ref) async => const SuggestionInputs(
              dishes: [toston, smoothie],
              pantryItems: [],
              aliases: {},
              assumedBasics: [],
            ),
          ),
          dishesProvider.overrideWith((ref) async => const [toston, smoothie]),
          pantryItemsProvider.overrideWith((ref) async => const []),
          assumedBasicsProvider.overrideWith((ref) async => const []),
          aliasesProvider.overrideWith((ref) async => const {}),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('dishes_search_field')), findsOneWidget);
    expect(find.byKey(const ValueKey('dishes_search_clear')), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('dishes_search_field')),
      'toston',
    );
    await tester.pumpAndSettle();

    expect(find.text('Tostón Crujiente'), findsOneWidget);
    expect(find.text('Batida de Lechoza'), findsNothing);
    expect(find.byKey(const ValueKey('dishes_search_clear')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('dishes_search_clear')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('dishes_search_clear')), findsNothing);
  });

  testWidgets('NotificationSettingsScreen persists toggles reliably without error snackbars', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      _wrapTestApp(
        const NotificationSettingsScreen(),
        overrides: [
          pantryItemsProvider.overrideWith(
            (ref) async => [
              PantryItem(
                id: 'p-1',
                name: 'Leche',
                category: 'lacteos',
                quantity: 1,
                unit: 'l',
                expiresAt: DateTime.now().add(const Duration(days: 2)),
              ),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    final extEs = ExtL10n.of('es');
    await tester.ensureVisible(find.text(extEs.tr('typeExpiration')));
    await tester.tap(find.text(extEs.tr('typeExpiration')));
    await tester.pumpAndSettle();

    expect(find.text(extEs.tr('notifSettingsSaveFailed')), findsNothing);
    final saved = await NotificationPreferences.load();
    expect(saved.expiration, isFalse);
  });

  test('All 18 appliance photos exist as valid JPEGs and are attributed in CREDITS.txt', () {
    expect(kKitchenAppliancesCatalog, hasLength(18));
    final creditsText = File('assets/appliances/CREDITS.txt').readAsStringSync();
    for (final appliance in kKitchenAppliancesCatalog) {
      final file = File(appliance.photoAsset);
      expect(file.existsSync(), isTrue, reason: 'Missing ${appliance.photoAsset}');
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(4096), reason: 'Too small ${appliance.photoAsset}');
      expect(bytes[0], 0xFF, reason: '${appliance.photoAsset} JPEG header[0]');
      expect(bytes[1], 0xD8, reason: '${appliance.photoAsset} JPEG header[1]');
      expect(creditsText, contains('${appliance.id}.jpg'));
    }
  });

  testWidgets('Redesigned Info, Credits, Guide, Legal, Stats & SettingsSelector UI checks', (
    tester,
  ) async {
    // 1. LegalHubScreen has no "Créditos de audio"
    await tester.pumpWidget(_wrapTestApp(const LegalHubScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Créditos de audio'), findsNothing);
    expect(find.text('Créditos'), findsOneWidget);

    Future<void> scrollUntilFound(String label) async {
      for (var i = 0; i < 16 && find.text(label).evaluate().isEmpty; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -350));
        await tester.pumpAndSettle();
      }
      expect(find.text(label), findsWidgets);
    }

    // 2. CreditsScreen organizes all 7 categories cleanly and gives Cookpad its own description
    await tester.pumpWidget(_wrapTestApp(const CreditsScreen()));
    await tester.pumpAndSettle();
    final extEs = ExtL10n.of('es');
    expect(find.text(extEs.tr('devIdentityCredits')), findsOneWidget);
    await scrollUntilFound(extEs.tr('cookpadDetail'));
    await scrollUntilFound(extEs.tr('appliancesCredits'));
    await scrollUntilFound(extEs.tr('techCredits'));

    // 3. UsageGuideScreen includes all 10 steps
    await tester.pumpWidget(_wrapTestApp(const UsageGuideScreen()));
    await tester.pumpAndSettle();
    await scrollUntilFound(extEs.tr('guideStep7Title'));
    await scrollUntilFound(extEs.tr('guideStep10Title'));

    // 4. AboutInnovatechScreen & LegalScreen render cleanly in dark mode
    await tester.pumpWidget(
      _wrapTestApp(
        const AboutInnovatechScreen(),
        themeMode: ThemeMode.dark,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(extEs.tr('innovatechOfficialSiteCta')), findsOneWidget);

    await tester.pumpWidget(
      _wrapTestApp(
        const LegalScreen(isPrivacy: false, owner: 'innovatech'),
        themeMode: ThemeMode.dark,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(extEs.tr('legalQuickSummary')), findsOneWidget);
    expect(find.byType(InnovatechIcon), findsWidgets);

    // 5. PurchaseStatsScreen uses circular badges with zero decorative parentheses
    await tester.pumpWidget(
      _wrapTestApp(
        const PurchaseStatsScreen(),
        overrides: [
          purchaseHistoryProvider.overrideWith(
            (ref) async => [
              PurchaseHistoryEntry(
                id: 'h1',
                product: 'Plátano Verde',
                quantity: 4,
                unit: 'unidad',
                category: 'frutas',
                purchasedAt: DateTime.now(),
                shoppingItemId: 's1',
                pantryItemId: 'p1',
                pantryCreated: true,
                quantityAdded: 4,
                pantryUpdatedAt: '2026-12-08T10:00:00Z',
              ),
            ],
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(extEs.tr('statsHeroTitle')), findsOneWidget);
    expect(find.text('Plátano Verde (1)'), findsNothing);
    expect(find.byType(CountBadge), findsWidgets);

    // 6. SettingsSelectorTile searchable modal has X clear button
    await tester.pumpWidget(
      _wrapTestApp(
        Scaffold(
          body: SettingsSelectorTile<String>(
            selectorKey: const ValueKey('test_sel'),
            title: 'Idioma',
            icon: Icons.language,
            value: 'es',
            searchable: true,
            options: const [
              SettingsSelectorOption(value: 'es', label: 'Español'),
              SettingsSelectorOption(value: 'en', label: 'English'),
            ],
            onSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('test_sel')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Eng');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('selector_option_Español')), findsNothing);
    expect(find.byKey(const ValueKey('selector_option_English')), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('selector_option_Español')), findsOneWidget);
  });
}
