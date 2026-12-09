import 'dart:io';

import 'package:alacena/app.dart';
import 'package:alacena/data/audio/sound_effects.dart';
import 'package:alacena/data/database/app_database.dart';
import 'package:alacena/data/notifications/notification_preferences.dart';
import 'package:alacena/data/repositories/local_repositories.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/models/smart_notification.dart';
import 'package:alacena/domain/repositories/repositories.dart';
import 'package:alacena/domain/services/food_categorizer.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/l10n/ext_localizations.dart';
import 'package:alacena/l10n/locale_utils.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:alacena/presentation/providers/smart_notification_providers.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _SilentAudioPlayer extends Fake implements AudioPlayer {
  final List<String> playedPaths = [];

  @override
  PlayerState get state => PlayerState.stopped;

  @override
  Future<void> stop() async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> setReleaseMode(ReleaseMode releaseMode) async {}

  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async {
    if (source is AssetSource) playedPaths.add(source.path);
  }

  @override
  Future<void> dispose() async {}
}

class _InMemoryPantryRepo implements PantryRepository {
  final List<PantryItem> items = [];

  @override
  Future<List<PantryItem>> getAll() async => List.of(items);

  @override
  Future<void> save(PantryItem item) async {
    final i = items.indexWhere((e) => e.id == item.id);
    if (i >= 0) {
      items[i] = item;
    } else {
      items.add(item);
    }
  }

  @override
  Future<void> delete(String id) async => items.removeWhere((e) => e.id == id);

  @override
  Future<void> restoreDeleted(String id) async {}
}

class _InMemoryShoppingRepo implements ShoppingRepository {
  final List<ShoppingItem> items = [];

  @override
  Future<List<ShoppingItem>> getAll() async => List.of(items);

  @override
  Future<void> add(ShoppingItem item) async {
    items.add(
      ShoppingItem(
        id: item.id.isEmpty ? 's-${items.length + 1}' : item.id,
        name: item.name,
        quantity: item.quantity,
        unit: item.unit,
        ingredientId: item.ingredientId,
        imageAsset: item.imageAsset,
      ),
    );
  }

  @override
  Future<void> update(ShoppingItem item) async {}

  @override
  Future<String?> markBought(String id) async => null;

  @override
  Future<void> delete(String id) async => items.removeWhere((e) => e.id == id);

  @override
  Future<void> restoreDeleted(String id) async {}
}

class _InMemoryJaleaDishRepo implements DishRepository {
  static const jaleaIngredient = CatalogIngredient(
    id: 'seed-jalea',
    name: 'Jalea',
    category: 'condimentos',
    defaultUnit: 'unidad',
    source: 'seed',
    imageAsset: 'assets/food/condiments/sweeteners/condiment-jelly.webp',
    aliases: ['jelly'],
    translations: {'es': 'Jalea', 'en': 'Jelly', 'fr': 'Gelée'},
  );

  @override
  Future<List<Dish>> getAll() async => const [];

  @override
  Future<Map<String, String>> getAliases() async => const {'jelly': 'jalea'};

  @override
  Future<List<AssumedBasic>> getAssumedBasics() async => const [];

  @override
  Future<void> setAssumedBasic(String ingredientId, bool enabled) async {}

  @override
  Future<List<CatalogIngredient>> getIngredientCatalog() async => const [
    jaleaIngredient,
    CatalogIngredient(
      id: 'seed-arroz',
      name: 'Arroz',
      category: 'granos',
      defaultUnit: 'kg',
      source: 'seed',
    ),
  ];

  @override
  Future<List<CatalogIngredient>> findIngredientMatches(String query) async =>
      query.toLowerCase().contains('jalea') ? const [jaleaIngredient] : const [];

  @override
  Future<List<CatalogIngredient>> findSimilarIngredients(String query) async =>
      const [];

  @override
  Future<CatalogIngredient> createUserIngredient({
    required String name,
    required String category,
    required String defaultUnit,
    List<String> aliases = const [],
  }) async =>
      jaleaIngredient;

  @override
  Future<void> saveUserRecipe(Dish recipe) async {}

  @override
  Future<void> deleteUserRecipe(String id) async {}

  @override
  Future<void> restoreUserRecipe(String id) async {}

  @override
  Future<void> setDishFavorite(String id, bool isFavorite) async {}
}

Widget _wrapTestApp(
  Widget child, {
  List<dynamic> overrides = const [],
  Locale locale = const Locale('es'),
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
      home: child,
    ),
  );
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    sqfliteFfiInit();
  });

  group('4.1 AboutAlacenaScreen keeps version & compile card; AboutInnovatechScreen stays concise', () {
    testWidgets(
      'AboutAlacenaScreen shows build/version card alongside public version on phone & tablet',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final extEs = ExtL10n.of('es');

        for (final size in const [Size(360, 800), Size(1280, 800)]) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;

          await tester.pumpWidget(_wrapTestApp(const AboutAlacenaScreen()));
          await tester.pumpAndSettle();
          expect(find.text('Alacena'), findsWidgets);
          expect(
            find.text('Versión 1.0.0 - Desarrollada por Innovatech'),
            findsWidgets,
          );
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('about_version_grid_card')),
            300,
          );
          expect(
            find.byKey(const ValueKey('about_version_grid_card')),
            findsOneWidget,
          );
          expect(find.text(extEs.tr('versionSectionTitle')), findsOneWidget);
          expect(find.text('v1.0.0'), findsOneWidget);
          expect(find.text('#1'), findsOneWidget);
          expect(find.text('net.innovatech.alacena'), findsOneWidget);
          await tester.scrollUntilVisible(
            find.text(extEs.tr('developedByInnovatech')),
            300,
          );
          expect(find.text(extEs.tr('developedByInnovatech')), findsOneWidget);
          expect(tester.takeException(), isNull);

          await tester.pumpWidget(_wrapTestApp(const AboutInnovatechScreen()));
          await tester.pumpAndSettle();
          expect(find.text('Acerca de Innovatech'), findsOneWidget);
          expect(find.text('Quiénes somos'), findsOneWidget);
          await tester.scrollUntilVisible(
            find.text(extEs.tr('developedByInnovatech')),
            300,
          );
          expect(find.text(extEs.tr('developedByInnovatech')), findsOneWidget);
          expect(
            find.byKey(const ValueKey('about_version_grid_card')),
            findsNothing,
          );
          expect(tester.takeException(), isNull);
        }

        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      },
    );
  });

  group('4.2 Notification Center individual mark-as-read & persistence', () {
    testWidgets(
      'marking a single notification read updates only that item, updates badge, preserves list/content, and persists',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final extEs = ExtL10n.of('es');
        final player = _SilentAudioPlayer();
        final sounds = SoundEffects(player: player);
        await sounds.initialize();

        final now = DateTime.now();
        final pantryItems = [
          PantryItem(
            id: 'p-leche',
            name: 'Leche Fresca',
            category: 'lácteos',
            quantity: 0,
            unit: 'l',
          ),
          PantryItem(
            id: 'p-yogur',
            name: 'Yogur Natural',
            category: 'lácteos',
            quantity: 2,
            unit: 'unidad',
            expiresAt: now.add(const Duration(days: 1)),
          ),
        ];

        List<dynamic> buildOverrides() => [
          notificationPreferencesProvider.overrideWith(
            (ref) async => const NotificationPreferences(),
          ),
          pantryItemsProvider.overrideWith((ref) async => pantryItems),
          shoppingItemsProvider.overrideWith((ref) async => const []),
          purchaseHistoryProvider.overrideWith((ref) async => const []),
          backupNotificationSnapshotProvider.overrideWith(
            (ref) async => const BackupNotificationSnapshot(),
          ),
          soundEffectsProvider.overrideWithValue(sounds),
        ];

        await tester.pumpWidget(
          _wrapTestApp(const NotificationsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(NotificationsScreen)),
        );
        final notifications = container.read(smartNotificationsProvider);
        expect(notifications.length, greaterThanOrEqualTo(2));
        final first = notifications[0];
        final second = notifications[1];
        final initialCount = notifications.length;

        expect(
          find.descendant(
            of: find.byKey(const ValueKey('notif_unread_counter')),
            matching: find.text('$initialCount'),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(ValueKey('notif_mark_read_${first.id}')),
          findsOneWidget,
        );
        expect(
          find.byKey(ValueKey('notif_mark_read_${second.id}')),
          findsOneWidget,
        );

        // Mark only the first notification as read individually.
        await tester.ensureVisible(
          find.byKey(ValueKey('notif_mark_read_${first.id}')),
        );
        await tester.tap(find.byKey(ValueKey('notif_mark_read_${first.id}')));
        await tester.pumpAndSettle();

        // Still on NotificationsScreen (did not navigate away or delete the card).
        expect(find.byType(NotificationsScreen), findsOneWidget);
        expect(
          find.byKey(ValueKey('smart_notif_${first.id}')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(ValueKey('smart_notif_${first.id}')),
            matching: find.text(first.title),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byKey(ValueKey('smart_notif_${first.id}')),
            matching: find.text(first.message),
          ),
          findsOneWidget,
        );

        // First switched to read state; second stayed unread.
        expect(
          find.byKey(ValueKey('notif_mark_read_${first.id}')),
          findsNothing,
        );
        expect(
          find.byKey(ValueKey('notif_read_badge_${first.id}')),
          findsOneWidget,
        );
        expect(
          find.text(extEs.tr('notificationReadLabel')),
          findsOneWidget,
        );
        expect(
          find.byKey(ValueKey('notif_mark_read_${second.id}')),
          findsOneWidget,
        );

        // Unread counter decremented by 1 and total items remained unchanged.
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('notif_unread_counter')),
            matching: find.text('${initialCount - 1}'),
          ),
          findsOneWidget,
        );
        expect(
          container.read(smartNotificationsProvider).length,
          initialCount,
        );

        // Calling markRead repeatedly is idempotent and does not affect others.
        await container
            .read(notificationInboxProvider.notifier)
            .markRead(first.id);
        expect(
          container.read(notificationInboxProvider).readIds,
          equals({first.id}),
        );

        // Rebuild in a fresh ProviderScope simulating app restart from SharedPreferences.
        await tester.pumpWidget(
          _wrapTestApp(const NotificationsScreen(), overrides: buildOverrides()),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(ValueKey('notif_read_badge_${first.id}')),
          findsOneWidget,
        );
        expect(
          find.byKey(ValueKey('notif_mark_read_${second.id}')),
          findsOneWidget,
        );

        // "Mark all as read" still marks remaining unread notifications.
        await tester.tap(find.byKey(const ValueKey('mark_all_notifications_read')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(ValueKey('notif_read_badge_${second.id}')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('mark_all_notifications_read')),
          findsNothing,
        );

        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  });

  group('4.3 Food "Jalea" catalog, upgrade, classification & UI integration', () {
    test(
      'AppDatabase seeds "Jalea" once cleanly, upgrades existing DB without duplicates, and classifies it coherently',
      () async {
        final dir = Directory.systemTemp.createTempSync('alacena-jalea-db-');
        AppDatabase? openDb;
        addTearDown(() async {
          try {
            await openDb?.close();
          } catch (_) {}
          try {
            if (dir.existsSync()) dir.deleteSync(recursive: true);
          } catch (_) {}
        });
        final dbPath = p.join(dir.path, 'alacena.db');

        // Simulate existing v9 user database before Jalea existed.
        final preExisting = await databaseFactoryFfi.openDatabase(
          dbPath,
          options: OpenDatabaseOptions(
            version: AppDatabase.schemaVersion,
            onCreate: (db, version) => AppDatabase.createSchema(db),
          ),
        );
        await preExisting.insert('pantry_items', {
          'id': 'p-arroz',
          'name': 'Arroz',
          'category': 'granos',
          'quantity': 2.0,
          'unit': 'kg',
          'created_at': '2026-10-01T00:00:00.000Z',
          'updated_at': '2026-10-01T00:00:00.000Z',
        });
        await preExisting.close();

        var appDb = AppDatabase(
          databaseFactoryOverride: databaseFactoryFfi,
          databasePathOverride: dbPath,
        );
        openDb = appDb;
        await appDb.seedIfNeeded();
        // Re-running seed must stay strictly idempotent.
        await appDb.seedIfNeeded();

        final dishRepo = LocalDishRepository(appDb);
        final catalog = await dishRepo.getIngredientCatalog();
        final jaleaMatches = catalog
            .where((e) => e.name.toLowerCase() == 'jalea')
            .toList();
        expect(jaleaMatches, hasLength(1));

        final jalea = jaleaMatches.single;
        expect(jalea.name, 'Jalea');
        expect(jalea.category, 'condimentos');
        expect(jalea.defaultUnit, 'unidad');
        expect(
          jalea.imageAsset,
          'assets/food/condiments/sweeteners/condiment-jelly.webp',
        );
        expect(File(jalea.imageAsset!).existsSync(), isTrue);
        expect(
          File('assets/food/_sources/CREDITOS.txt').readAsStringSync(),
          contains('Jalea:'),
        );
        expect(
          File('assets/food/_sources/CREDITOS.txt').readAsStringSync(),
          contains('Comparison_of_Strawberry_Jam_and_Jelly.jpg'),
        );
        expect(jalea.aliases, contains('jelly'));
        for (final code in supportedLanguageCodes) {
          expect(jalea.localizedName(code).trim(), isNotEmpty);
        }
        expect(
          classifyAssumedFoodCategory(name: jalea.name, rawCategory: jalea.category),
          AssumedFoodCategory.seasonings,
        );
        expect(
          classifyAssumedFoodCategory(name: 'Jalea'),
          AssumedFoodCategory.seasonings,
        );

        final pantryRepo = LocalPantryRepository(appDb);
        final shoppingRepo = LocalShoppingRepository(appDb);
        await pantryRepo.save(
          PantryItem(
            id: 'p-jalea-1',
            name: jalea.name,
            category: jalea.category,
            quantity: 1,
            unit: jalea.defaultUnit,
            ingredientId: jalea.id,
          ),
        );
        await pantryRepo.save(
          PantryItem(
            id: 'p-jalea-1',
            name: jalea.name,
            category: jalea.category,
            quantity: 2,
            unit: 'cda',
            ingredientId: jalea.id,
          ),
        );
        await shoppingRepo.add(
          ShoppingItem(
            id: 's-jalea-1',
            name: jalea.name,
            quantity: 1,
            unit: jalea.defaultUnit,
            ingredientId: jalea.id,
          ),
        );

        await appDb.close();
        openDb = null;

        // Reopen from disk and confirm catalog, Pantry & Shopping entries persist without duplicates.
        appDb = AppDatabase(
          databaseFactoryOverride: databaseFactoryFfi,
          databasePathOverride: dbPath,
        );
        openDb = appDb;
        final reopenedCatalog = await LocalDishRepository(
          appDb,
        ).getIngredientCatalog();
        expect(
          reopenedCatalog.where((e) => e.name == 'Jalea'),
          hasLength(1),
        );
        final reopenedPantry = await LocalPantryRepository(appDb).getAll();
        final savedJaleaPantry = reopenedPantry.firstWhere(
          (item) => item.name == 'Jalea',
        );
        expect(savedJaleaPantry.quantity, 2);
        expect(savedJaleaPantry.unit, 'cda');
        final reopenedShopping = await LocalShoppingRepository(appDb).getAll();
        expect(reopenedShopping.any((item) => item.name == 'Jalea'), isTrue);
        await appDb.close();
        openDb = null;
      },
    );

    testWidgets(
      'QuickCatalog finds "Jalea", searches by alias, renders without broken assets, and adds to Pantry & Shopping',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final pantryRepo = _InMemoryPantryRepo();
        final shoppingRepo = _InMemoryShoppingRepo();
        final dishRepo = _InMemoryJaleaDishRepo();
        final player = _SilentAudioPlayer();
        final sounds = SoundEffects(player: player);
        await sounds.initialize();

        await tester.pumpWidget(
          _wrapTestApp(
            const QuickCatalogScreen(),
            overrides: [
              dishRepositoryProvider.overrideWithValue(dishRepo),
              pantryRepositoryProvider.overrideWithValue(pantryRepo),
              shoppingRepositoryProvider.overrideWithValue(shoppingRepo),
              soundEffectsProvider.overrideWithValue(sounds),
            ],
          ),
        );
        await tester.pumpAndSettle();

        // Search by alias ("jelly") -> finds "Jalea".
        await tester.enterText(
          find.byKey(const ValueKey('quick_catalog_search_field')),
          'jelly',
        );
        await tester.pumpAndSettle();
        final catalogJaleaTile = find.descendant(
          of: find.byType(ListTile),
          matching: find.text('Jalea'),
        );
        expect(catalogJaleaTile, findsOneWidget);

        // Search by exact name ("Jalea") -> renders cleanly without broken images.
        await tester.enterText(
          find.byKey(const ValueKey('quick_catalog_search_field')),
          'Jalea',
        );
        await tester.pumpAndSettle();
        expect(catalogJaleaTile, findsOneWidget);
        expect(tester.takeException(), isNull);

        // Tap Jalea -> adds to Pantry directly.
        await tester.tap(catalogJaleaTile);
        await tester.pumpAndSettle();
        expect(pantryRepo.items.any((item) => item.name == 'Jalea'), isTrue);

        // Switch target to Shopping and add Jalea to Shopping list cleanly.
        await tester.tap(
          find.descendant(
            of: find.byKey(const ValueKey('quick_catalog_target_switch')),
            matching: find.text('Compras'),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(catalogJaleaTile);
        await tester.pumpAndSettle();
        expect(shoppingRepo.items.any((item) => item.name == 'Jalea'), isTrue);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 4));
      },
    );

    testWidgets(
      'CreditsScreen displays Jalea photo attribution inside image sources',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final extEs = ExtL10n.of('es');

        await tester.pumpWidget(_wrapTestApp(const CreditsScreen()));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text(extEs.tr('viewImageSources')),
          300,
        );
        await tester.tap(find.text(extEs.tr('viewImageSources')));
        await tester.pumpAndSettle();

        expect(find.textContaining('Jalea:'), findsOneWidget);
        expect(
          find.textContaining('Comparison_of_Strawberry_Jam_and_Jelly.jpg'),
          findsOneWidget,
        );
      },
    );
  });
}
