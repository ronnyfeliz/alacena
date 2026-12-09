import 'dart:convert';
import 'dart:io';

import 'package:alacena/app.dart';
import 'package:alacena/data/audio/sound_effects.dart';
import 'package:alacena/data/database/app_database.dart';
import 'package:alacena/data/repositories/local_repositories.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/models/appliance_models.dart';
import 'package:alacena/domain/repositories/repositories.dart';
import 'package:alacena/domain/services/food_categorizer.dart';
import 'package:alacena/domain/validation/input_validation.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/l10n/ext_localizations.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:alacena/presentation/providers/appliance_providers.dart';
import 'package:alacena/presentation/screens/appliances_screen.dart';
import 'package:alacena/presentation/widgets/app_toast.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeAudioPlayer extends Fake implements AudioPlayer {
  final List<(Source source, double? volume)> playCalls = [];
  int stopCalls = 0;
  PlayerState currentState = PlayerState.stopped;

  @override
  PlayerState get state => currentState;

  @override
  Future<void> stop() async {
    stopCalls++;
    currentState = PlayerState.stopped;
  }

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> setReleaseMode(ReleaseMode releaseMode) async {}

  @override
  Future<void> dispose() async {
    currentState = PlayerState.disposed;
  }

  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async {
    playCalls.add((source, volume));
    currentState = PlayerState.playing;
  }
}

class _FakePantryRepository implements PantryRepository {
  _FakePantryRepository({List<PantryItem>? initial, this.throwOnSave = false})
    : items = List.of(initial ?? const []);

  final List<PantryItem> items;
  final bool throwOnSave;
  int saveCalls = 0;

  @override
  Future<List<PantryItem>> getAll() async => List.of(items);

  @override
  Future<void> save(PantryItem item) async {
    saveCalls++;
    if (throwOnSave) throw StateError('db write failed');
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

class _FakeShoppingRepository implements ShoppingRepository {
  _FakeShoppingRepository([List<ShoppingItem>? initial])
    : items = List.of(initial ?? const []);

  final List<ShoppingItem> items;

  @override
  Future<List<ShoppingItem>> getAll() async => List.of(items);

  @override
  Future<void> add(ShoppingItem item) async => items.add(item);

  @override
  Future<void> update(ShoppingItem item) async {
    final index = items.indexWhere((e) => e.id == item.id);
    if (index >= 0) items[index] = item;
  }

  @override
  Future<void> delete(String id) async =>
      items.removeWhere((item) => item.id == id);

  @override
  Future<void> restoreDeleted(String id) async {}

  @override
  Future<String?> markBought(String id) async => null;
}

class _FakeDishRepository implements DishRepository {
  _FakeDishRepository({
    List<Dish>? dishes,
    List<AssumedBasic>? basics,
    List<CatalogIngredient>? catalog,
  }) : dishes = List.of(dishes ?? const []),
       basics = List.of(basics ?? const []),
       catalog = List.of(catalog ?? const []);

  final List<Dish> dishes;
  final List<AssumedBasic> basics;
  final List<CatalogIngredient> catalog;
  final List<(String id, bool enabled)> toggledCalls = [];

  @override
  Future<List<Dish>> getAll() async => List.of(dishes);

  @override
  Future<Map<String, String>> getAliases() async => const {};

  @override
  Future<List<AssumedBasic>> getAssumedBasics() async => List.of(basics);

  @override
  Future<void> setAssumedBasic(String ingredientId, bool enabled) async {
    toggledCalls.add((ingredientId, enabled));
    for (var i = 0; i < basics.length; i++) {
      if (basics[i].ingredientId == ingredientId) {
        final current = basics[i];
        basics[i] = AssumedBasic(
          ingredientId: current.ingredientId,
          name: current.name,
          enabled: enabled,
          category: current.category,
          imageAsset: current.imageAsset,
          translations: current.translations,
        );
      }
    }
  }

  @override
  Future<List<CatalogIngredient>> getIngredientCatalog() async =>
      List.of(catalog);

  @override
  Future<List<CatalogIngredient>> findIngredientMatches(String query) async =>
      const [];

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
    id: 'ing-user-1',
    name: name,
    category: category,
    defaultUnit: defaultUnit,
    source: 'user',
  );

  @override
  Future<void> saveUserRecipe(Dish recipe) async {}

  @override
  Future<void> deleteUserRecipe(String id) async {}

  @override
  Future<void> restoreUserRecipe(String id) async {}

  @override
  Future<void> setDishFavorite(String id, bool isFavorite) async {}
}

Widget _wrapApp(
  Widget home, {
  Locale locale = const Locale('es'),
  List<dynamic> overrides = const [],
}) {
  return ProviderScope(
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

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    sqfliteFfiInit();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(AppToast.dismiss);

  group('7.1 Assumed Basics 12-category organization & UI', () {
    test(
      'FoodCategorizer accurately classifies tricky foods without substring false positives',
      () {
        expect(
          classifyAssumedFoodCategory(name: 'Molondrón', rawCategory: 'otros'),
          AssumedFoodCategory.vegetables,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Tomate', rawCategory: 'otros'),
          AssumedFoodCategory.vegetables,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Sardinas', rawCategory: 'proteína'),
          AssumedFoodCategory.seafood,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Atún', rawCategory: 'proteína'),
          AssumedFoodCategory.seafood,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Camarones', rawCategory: 'proteína'),
          AssumedFoodCategory.seafood,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Aceite de oliva', rawCategory: 'básicos'),
          AssumedFoodCategory.oils,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Mantequilla', rawCategory: 'lácteos'),
          AssumedFoodCategory.oils,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Habichuelas negras', rawCategory: 'granos'),
          AssumedFoodCategory.legumes,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Guandules', rawCategory: 'granos'),
          AssumedFoodCategory.legumes,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Harina de trigo', rawCategory: 'despensa'),
          AssumedFoodCategory.bakery,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Pan sobao', rawCategory: 'despensa'),
          AssumedFoodCategory.bakery,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Ajo', rawCategory: 'condimentos'),
          AssumedFoodCategory.seasonings,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Queso blanco', rawCategory: 'lácteos'),
          AssumedFoodCategory.dairy,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Pollo', rawCategory: 'carnes'),
          AssumedFoodCategory.meats,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Arroz blanco', rawCategory: 'granos'),
          AssumedFoodCategory.grains,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Chinola', rawCategory: 'frutas'),
          AssumedFoodCategory.fruits,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Café molido', rawCategory: 'bebidas'),
          AssumedFoodCategory.beverages,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Ingrediente raro xyz', rawCategory: 'otros'),
          AssumedFoodCategory.other,
        );
      },
    );

    test(
      'LocalDishRepository.getAssumedBasics classifies all seeded catalog ingredients deterministically with no duplicates',
      () async {
        final db = await databaseFactoryFfi.openDatabase(
          inMemoryDatabasePath,
          options: OpenDatabaseOptions(
            version: AppDatabase.schemaVersion,
            onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
            onCreate: (db, version) => AppDatabase.createSchema(db),
          ),
        );
        addTearDown(db.close);

        final repo = LocalDishRepository(AppDatabase(testDatabase: db));
        final basics = await repo.getAssumedBasics();
        expect(basics.length, greaterThanOrEqualTo(100));

        final seenIds = <String>{};
        final categoryCounts = <AssumedFoodCategory, int>{};
        for (final item in basics) {
          expect(
            seenIds.add(item.ingredientId),
            isTrue,
            reason: 'Duplicate AssumedBasic ${item.ingredientId}',
          );
          final category = classifyAssumedFoodCategory(
            name: item.name,
            rawCategory: item.category,
          );
          categoryCounts.update(category, (v) => v + 1, ifAbsent: () => 1);
        }

        // Most primary categories should be populated from the seeded catalog.
        expect(categoryCounts.length, greaterThanOrEqualTo(10));
        expect(categoryCounts[AssumedFoodCategory.fruits] ?? 0, greaterThan(0));
        expect(categoryCounts[AssumedFoodCategory.vegetables] ?? 0, greaterThan(0));
        expect(categoryCounts[AssumedFoodCategory.seasonings] ?? 0, greaterThan(0));
      },
    );

    testWidgets(
      'AssumedBasicsScreen groups foods by category, supports expand/collapse, empty state, localization, persistence & cross-category search',
      (tester) async {
        final dishRepo = _FakeDishRepository(
          basics: const [
            AssumedBasic(
              ingredientId: 'ing-ajo',
              name: 'Ajo',
              enabled: true,
              category: 'condimentos',
              translations: {'en': 'Garlic'},
            ),
            AssumedBasic(
              ingredientId: 'ing-sal',
              name: 'Sal',
              enabled: true,
              category: 'condimentos',
              translations: {'en': 'Salt'},
            ),
            AssumedBasic(
              ingredientId: 'ing-limon',
              name: 'Limón',
              enabled: false,
              category: 'frutas',
              translations: {'en': 'Lime'},
            ),
            AssumedBasic(
              ingredientId: 'ing-tomate',
              name: 'Tomate',
              enabled: true,
              category: 'verduras',
              translations: {'en': 'Tomato'},
            ),
          ],
        );

        await tester.pumpWidget(
          _wrapApp(
            const AssumedBasicsScreen(),
            overrides: [dishRepositoryProvider.overrideWithValue(dishRepo)],
          ),
        );
        await tester.pumpAndSettle();

        // Category chips and grouped sections are rendered (with small catalog <= 12 items, all non-empty categories start expanded).
        expect(find.byKey(const ValueKey('assumed_cat_chip_all')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('assumed_category_section_fruits')),
          findsOneWidget,
        );
        expect(find.text('Limón'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('assumed_category_section_seasonings')),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.byKey(const ValueKey('assumed_category_section_seasonings')),
          findsOneWidget,
        );
        expect(find.text('Ajo'), findsOneWidget);

        // Scroll back to top, collapse all, then expand all again to verify toggle behavior.
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('assumed_toggle_expand_all')),
          -250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(const ValueKey('assumed_toggle_expand_all')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('assumed_basic_ing-limon')), findsNothing);
        expect(find.byKey(const ValueKey('assumed_basic_ing-ajo')), findsNothing);

        await tester.tap(find.byKey(const ValueKey('assumed_toggle_expand_all')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('assumed_basic_ing-limon')), findsOneWidget);

        // Collapse again before testing search auto-expansion across ALL categories.
        await tester.tap(find.byKey(const ValueKey('assumed_toggle_expand_all')));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('assumed_basic_ing-ajo')), findsNothing);

        // Search works across ALL categories even while collapsed or filtered!
        await tester.tap(find.byKey(const ValueKey('assumed_cat_chip_fruits')));
        await tester.pumpAndSettle();
        // Select an empty category first (beverages) to verify empty category UI.
        final beveragesChip = find.byKey(
          const ValueKey('assumed_cat_chip_beverages'),
        );
        await tester.ensureVisible(beveragesChip);
        await tester.pumpAndSettle();
        await tester.tap(beveragesChip);
        await tester.pumpAndSettle();
        expect(
          find.text(ExtL10n.of('es').tr('assumedCategoryEmpty')),
          findsOneWidget,
        );

        // Entering search resets filter to scan across ALL categories and auto-expands matches.
        await tester.enterText(
          find.byKey(const ValueKey('assumed_basics_search')),
          'Ajo',
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('assumed_basic_ing-ajo')), findsOneWidget);
        expect(find.byKey(const ValueKey('assumed_basic_ing-limon')), findsNothing);

        // Toggling an assumed basic persists via DishRepository.setAssumedBasic without duplicates.
        final ajoSwitch = find.byKey(const ValueKey('assumed_basic_ing-ajo'));
        await tester.ensureVisible(ajoSwitch);
        await tester.pumpAndSettle();
        await tester.tap(ajoSwitch);
        await tester.pumpAndSettle();
        expect(dishRepo.toggledCalls, [('ing-ajo', false)]);
        expect(
          dishRepo.basics.where((e) => e.ingredientId == 'ing-ajo').single.enabled,
          isFalse,
        );

        // Localized food names work when locale switches to EN.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          _wrapApp(
            const AssumedBasicsScreen(),
            locale: const Locale('en'),
            overrides: [dishRepositoryProvider.overrideWithValue(dishRepo)],
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Lime'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Garlic'),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Garlic'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  });

  group('7.2 Manual Pantry add success sound', () {
    test(
      'SoundEffects plays single deduplicated success sound and respects enable/mute/volume preferences',
      () async {
        final player = _FakeAudioPlayer();
        final sounds = SoundEffects(player: player);
        await sounds.initialize();
        await sounds.setVolume(0.45);

        await sounds.play(AlacenaSound.success);
        expect(player.playCalls.length, 1);
        expect((player.playCalls.single.$1 as AssetSource).path, 'sounds/sucess.mp3');
        expect(player.playCalls.single.$2, closeTo(0.45, 1e-6));
        expect(player.stopCalls, 0);

        // Rapid duplicate success triggers within 180ms are deduplicated cleanly.
        await sounds.play(AlacenaSound.success);
        expect(player.playCalls.length, 1);
        expect(player.stopCalls, 0);

        // Playing another sound while active stops the active player first.
        await sounds.play(AlacenaSound.click);
        expect(player.stopCalls, 1);
        expect(player.playCalls.length, 2);

        // Disabled per-sound preference blocks playback.
        await sounds.setSoundEnabled(AlacenaSound.success, false);
        await sounds.play(AlacenaSound.success);
        expect(player.playCalls.length, 2);

        // Re-enabled per-sound, blocked by global disable.
        await sounds.setSoundEnabled(AlacenaSound.success, true);
        await sounds.setEnabled(false);
        await sounds.play(AlacenaSound.success);
        expect(player.playCalls.length, 2);
      },
    );

    testWidgets(
      'PantryScreen manual add plays success sound ONLY after confirmed save, never on validation or save error',
      (tester) async {
        final player = _FakeAudioPlayer();
        final soundEffects = SoundEffects(player: player);
        await soundEffects.initialize();
        final pantryRepo = _FakePantryRepository();

        await tester.pumpWidget(
          _wrapApp(
            const PantryScreen(),
            overrides: [
              pantryRepositoryProvider.overrideWithValue(pantryRepo),
              soundEffectsProvider.overrideWithValue(soundEffects),
            ],
          ),
        );
        await tester.pumpAndSettle();

        // 1. Open dialog via FAB -> validation failure -> ZERO success sounds!
        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        final successBeforeInvalid = player.playCalls
            .where((c) => (c.$1 as AssetSource).path == 'sounds/sucess.mp3')
            .length;
        expect(successBeforeInvalid, 0);

        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pumpAndSettle();
        final successAfterInvalid = player.playCalls
            .where((c) => (c.$1 as AssetSource).path == 'sounds/sucess.mp3')
            .length;
        expect(successAfterInvalid, 0);
        expect(pantryRepo.saveCalls, 0);

        // 2. Fill valid product and save -> ONE success sound!
        final fields = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        );
        await tester.enterText(fields.at(0), 'Arroz Premium');
        await tester.enterText(fields.at(1), '2');
        await tester.tap(find.byType(DropdownButtonFormField<String>).at(1));
        await tester.pumpAndSettle();
        await tester.tap(find.text('kg').last);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pumpAndSettle();

        expect(pantryRepo.items.length, 1);
        final successAfterSave = player.playCalls
            .where((c) => (c.$1 as AssetSource).path == 'sounds/sucess.mp3')
            .length;
        expect(successAfterSave, 1);

        // 3. Repository failure must NOT play success sound (plays error sound instead).
        final failingRepo = _FakePantryRepository(throwOnSave: true);
        final errorPlayer = _FakeAudioPlayer();
        final errorSounds = SoundEffects(player: errorPlayer);
        await errorSounds.initialize();
        await tester.pumpWidget(
          _wrapApp(
            const PantryScreen(),
            overrides: [
              pantryRepositoryProvider.overrideWithValue(failingRepo),
              soundEffectsProvider.overrideWithValue(errorSounds),
            ],
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        final errFields = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        );
        await tester.enterText(errFields.at(0), 'Avena');
        await tester.enterText(errFields.at(1), '1');
        await tester.tap(find.byType(DropdownButtonFormField<String>).at(1));
        await tester.pumpAndSettle();
        await tester.tap(find.text('kg').last);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pumpAndSettle();

        expect(
          errorPlayer.playCalls
              .where((c) => (c.$1 as AssetSource).path == 'sounds/sucess.mp3'),
          isEmpty,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  });

  group('7.3 Mark Pantry item out of stock (agotado) SQLite v9 & UI', () {
    test(
      'AppDatabase upgrades v8 broken triggers to v9, allows saving quantity 0, persists across reopen, rejects negatives, and supports restocking',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('alacena-p4-v9-');
        addTearDown(() async {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });
        final dbPath = p.join(tempDir.path, 'alacena.sqlite');

        // Create a realistic legacy v8 DB with the buggy `NEW.quantity <= 0` trigger.
        final legacyDb = await databaseFactoryFfi.openDatabase(
          dbPath,
          options: OpenDatabaseOptions(
            version: 8,
            onCreate: (db, version) async {
              await AppDatabase.createSchema(db);
              await db.execute('DROP TRIGGER IF EXISTS pantry_items_validate_insert;');
              await db.execute('DROP TRIGGER IF EXISTS pantry_items_validate_update;');
              await db.execute('''
                CREATE TRIGGER pantry_items_validate_insert
                BEFORE INSERT ON pantry_items
                FOR EACH ROW
                WHEN length(trim(NEW.name)) = 0 OR length(NEW.name) > 80 OR NEW.quantity <= 0 OR NEW.quantity > 100000 OR length(trim(NEW.unit)) = 0
                BEGIN
                  SELECT RAISE(ABORT, 'input validation failed');
                END;
              ''');
              await db.execute('''
                CREATE TRIGGER pantry_items_validate_update
                BEFORE UPDATE ON pantry_items
                FOR EACH ROW
                WHEN length(trim(NEW.name)) = 0 OR length(NEW.name) > 80 OR NEW.quantity <= 0 OR NEW.quantity > 100000 OR length(trim(NEW.unit)) = 0
                BEGIN
                  SELECT RAISE(ABORT, 'input validation failed');
                END;
              ''');
            },
          ),
        );
        await legacyDb.insert('pantry_items', {
          'id': 'pantry-sal-1',
          'name': 'Sal marina',
          'category': 'Condimentos',
          'quantity': 2.0,
          'unit': 'kg',
          'is_assumed': 1,
          'created_at': '2026-10-01T00:00:00.000Z',
          'updated_at': '2026-10-01T00:00:00.000Z',
        });
        // Confirm v8 trigger previously broke marking out-of-stock (quantity = 0).
        await expectLater(
          () => legacyDb.update(
            'pantry_items',
            {'quantity': 0.0},
            where: 'id = ?',
            whereArgs: ['pantry-sal-1'],
          ),
          throwsA(isA<DatabaseException>()),
        );
        await legacyDb.close();

        // Open with AppDatabase -> migrates automatically to schemaVersion 9!
        var appDb = AppDatabase(
          databaseFactoryOverride: databaseFactoryFfi,
          databasePathOverride: dbPath,
        );
        final rawDb = await appDb.database;
        expect(await rawDb.getVersion(), AppDatabase.schemaVersion);
        expect(AppDatabase.schemaVersion, 9);

        final pantryRepo = LocalPantryRepository(appDb);
        final before = (await pantryRepo.getAll()).single;
        expect(before.quantity, 2.0);
        expect(before.isAssumed, isTrue);

        // Save quantity = 0 (out of stock).
        await pantryRepo.save(
          PantryItem(
            id: before.id,
            name: before.name,
            category: before.category,
            quantity: 0,
            unit: before.unit,
            location: before.location,
            expiresAt: before.expiresAt,
            photoPath: before.photoPath,
            note: before.note,
            ingredientId: before.ingredientId,
            isAssumed: before.isAssumed,
          ),
        );

        // Negative quantity must still be rejected.
        await expectLater(
          () => pantryRepo.save(
            PantryItem(
              id: before.id,
              name: before.name,
              category: before.category,
              quantity: -1,
              unit: before.unit,
              isAssumed: before.isAssumed,
            ),
          ),
          throwsA(isA<InputValidationException>()),
        );
        await appDb.close();

        // Reopen database from disk -> persists quantity == 0 without duplicates!
        appDb = AppDatabase(
          databaseFactoryOverride: databaseFactoryFfi,
          databasePathOverride: dbPath,
        );
        final reopenedRepo = LocalPantryRepository(appDb);
        final allAfterReopen = await reopenedRepo.getAll();
        expect(allAfterReopen.length, 1);
        expect(allAfterReopen.single.quantity, 0);
        expect(allAfterReopen.single.category, 'Condimentos');
        expect(allAfterReopen.single.isAssumed, isTrue);

        // Restock via shopping markBought without duplicating rows.
        final shoppingRepo = LocalShoppingRepository(appDb);
        await shoppingRepo.add(
          const ShoppingItem(
            id: '',
            name: 'Sal marina',
            quantity: 3,
            unit: 'kg',
          ),
        );
        final pendingShopping = await shoppingRepo.getAll();
        await shoppingRepo.markBought(pendingShopping.single.id);

        final afterRestock = await reopenedRepo.getAll();
        expect(afterRestock.length, 1);
        expect(afterRestock.single.quantity, 3);
        expect(afterRestock.single.isAssumed, isTrue);
        await appDb.close();
      },
    );

    testWidgets(
      'PantryScreen long-press mark out of stock sets quantity 0, keeps isAssumed, shows Agotado badge and filter',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        final repo = _FakePantryRepository(
          initial: const [
            PantryItem(
              id: 'p-sal',
              name: 'Sal yodada',
              category: 'Condimentos',
              quantity: 2,
              unit: 'unidad',
              isAssumed: true,
            ),
            PantryItem(
              id: 'p-arroz',
              name: 'Arroz selecto',
              category: 'Granos',
              quantity: 5,
              unit: 'lb',
            ),
          ],
        );

        await tester.pumpWidget(
          _wrapApp(
            const PantryScreen(),
            overrides: [pantryRepositoryProvider.overrideWithValue(repo)],
          ),
        );
        await tester.pumpAndSettle();

        await tester.longPress(find.text('Sal yodada'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Marcar como agotado'));
        await tester.pumpAndSettle();

        final updatedSal = repo.items.firstWhere((e) => e.id == 'p-sal');
        expect(updatedSal.quantity, 0);
        expect(updatedSal.isAssumed, isTrue);
        expect(find.text('Agotado'), findsOneWidget);

        // Filter by Out of stock (Agotado).
        await tester.tap(find.widgetWithText(FilterChip, 'Filtros'));
        await tester.pumpAndSettle();
        final outOfStockFilter = find.widgetWithText(FilterChip, 'Agotado');
        await tester.ensureVisible(outOfStockFilter);
        await tester.tap(outOfStockFilter);
        await tester.pumpAndSettle();
        expect(find.text('Sal yodada'), findsOneWidget);
        expect(find.text('Arroz selecto'), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  });

  group('7.4 & 7.5 Mis equipos circular counters & Información adicional', () {
    test(
      'UserAppliance decodes legacy JSON with null price/age and persists new fields via UserAppliancesNotifier',
      () async {
        // Legacy record with no price / ageValue / ageUnit must NOT get invented defaults.
        final legacy = UserAppliance.fromJson(const {
          'applianceId': 'blender',
          'quantity': 2,
          'notes': 'De vidrio',
          'addedAt': '2026-01-10T00:00:00.000',
        });
        expect(legacy.applianceId, 'blender');
        expect(legacy.quantity, 2);
        expect(legacy.price, isNull);
        expect(legacy.ageValue, isNull);
        expect(legacy.ageUnit, isNull);

        SharedPreferences.setMockInitialValues({
          kUserAppliancesPrefsKey: jsonEncode([
            {
              'applianceId': 'blender',
              'quantity': 1,
              'addedAt': '2026-01-10T00:00:00.000',
            },
          ]),
        });

        final container = ProviderContainer();
        addTearDown(container.dispose);
        // Let SharedPreferences async load settle.
        await container.read(userAppliancesProvider.notifier).addOrIncrement(
          'air_fryer',
          quantity: 1,
          price: 6850,
          ageValue: 8,
          ageUnit: ApplianceAgeUnit.months,
        );

        await container.read(userAppliancesProvider.notifier).updateAppliance(
          'air_fryer',
          quantity: 2,
          price: 7200,
          ageValue: 2,
          ageUnit: ApplianceAgeUnit.years,
        );

        final saved = container
            .read(userAppliancesProvider)
            .firstWhere((e) => e.applianceId == 'air_fryer');
        expect(saved.quantity, 2);
        expect(saved.price, 7200);
        expect(saved.ageValue, 2);
        expect(saved.ageUnit, ApplianceAgeUnit.years);

        // Reload in a fresh container -> verify persisted values survived!
        final reloadedContainer = ProviderContainer();
        addTearDown(reloadedContainer.dispose);
        reloadedContainer.read(userAppliancesProvider);
        await Future<void>.delayed(const Duration(milliseconds: 50));
        final reloaded = reloadedContainer
            .read(userAppliancesProvider)
            .firstWhere((e) => e.applianceId == 'air_fryer');
        expect(reloaded.price, 7200);
        expect(reloaded.ageValue, 2);
        expect(reloaded.ageUnit, ApplianceAgeUnit.years);
      },
    );

    testWidgets(
      'AppliancesScreen Mis equipos renders circular counters without parentheses across 360x800 and 1280x800 and manages Precio & Tiempo',
      (tester) async {
        SharedPreferences.setMockInitialValues({
          kUserAppliancesPrefsKey: jsonEncode([
            {
              'applianceId': 'blender',
              'quantity': 2,
              'addedAt': '2026-01-10T00:00:00.000',
            },
          ]),
        });
        final pantryRepo = _FakePantryRepository();
        final dishRepo = _FakeDishRepository();
        final shoppingRepo = _FakeShoppingRepository();

        // Compact phone width (360x800): verify zero overflow and circular counters without parentheses.
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          _wrapApp(
            const AppliancesScreen(),
            overrides: [
              pantryRepositoryProvider.overrideWithValue(pantryRepo),
              dishRepositoryProvider.overrideWithValue(dishRepo),
              shoppingRepositoryProvider.overrideWithValue(shoppingRepo),
            ],
          ),
        );
        await tester.pumpAndSettle();

        // Verify Tab header uses circular counter without parentheses!
        final tabFinder = find.byKey(const ValueKey('my_appliances_tab'));
        expect(tabFinder, findsOneWidget);
        expect(
          find.descendant(of: tabFinder, matching: find.textContaining('(')),
          findsNothing,
        );
        expect(find.byKey(const ValueKey('my_appliances_tab_badge')), findsOneWidget);

        // Verify card quantity badge is a circular shape containing '2' with NO '×' or parentheses.
        final qtyBadgeFinder = find.byKey(const ValueKey('appliance_qty_badge_blender'));
        expect(qtyBadgeFinder, findsOneWidget);
        expect(
          find.descendant(of: qtyBadgeFinder, matching: find.text('2')),
          findsOneWidget,
        );
        final qtyContainer = tester.widget<Container>(
          find.descendant(of: qtyBadgeFinder, matching: find.byType(Container)),
        );
        expect((qtyContainer.decoration as BoxDecoration).shape, BoxShape.circle);

        // Tablet/wide size (1280x800) layout also clean.
        tester.view.physicalSize = const Size(1280, 800);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Open Edit dialog to test Información adicional (Precio & Tiempo).
        tester.view.physicalSize = const Size(800, 1000);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('edit_appliance_blender')));
        await tester.pumpAndSettle();

        expect(find.text('Información adicional'), findsOneWidget);
        final priceField = find.byKey(const ValueKey('appliance_price_field'));
        final timeField = find.byKey(const ValueKey('appliance_time_field'));
        expect(priceField, findsOneWidget);
        expect(timeField, findsOneWidget);

        // Reject negative values without closing dialog!
        await tester.enterText(priceField, '-50');
        await tester.enterText(timeField, '-3');
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text(ExtL10n.of('es').tr('invalidPriceError')), findsOneWidget);
        expect(find.text(ExtL10n.of('es').tr('invalidTimeError')), findsOneWidget);

        // Save valid Precio & Tiempo in Meses.
        await tester.enterText(priceField, '12500');
        await tester.enterText(timeField, '6');
        await tester.tap(find.byKey(const ValueKey('appliance_time_unit_months')));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);

        expect(find.text('RD\$ 12,500'), findsOneWidget);
        expect(find.text('6 Meses'), findsOneWidget);

        // Reopen, edit Tiempo to Años, then clear both back to optional empty.
        await tester.tap(find.byKey(const ValueKey('edit_appliance_blender')));
        await tester.pumpAndSettle();
        await tester.enterText(timeField, '2');
        await tester.tap(find.byKey(const ValueKey('appliance_time_unit_years')));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pumpAndSettle();
        expect(find.text('2 Años'), findsOneWidget);

        // Clear both fields -> saves cleanly with null metadata!
        await tester.tap(find.byKey(const ValueKey('edit_appliance_blender')));
        await tester.pumpAndSettle();
        await tester.enterText(priceField, '');
        await tester.enterText(timeField, '');
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pumpAndSettle();
        expect(find.text('RD\$ 12,500'), findsNothing);
        expect(find.text('2 Años'), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  });
}
