import 'dart:convert';
import 'dart:io';

import 'package:alacena/app.dart';
import 'package:alacena/data/audio/sound_effects.dart';
import 'package:alacena/data/notifications/expiration_notifications.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/models/appliance_models.dart';
import 'package:alacena/domain/repositories/repositories.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/l10n/ext_localizations.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:alacena/presentation/providers/appliance_providers.dart';
import 'package:alacena/presentation/providers/smart_notification_providers.dart';
import 'package:alacena/presentation/screens/appliances_screen.dart';
import 'package:alacena/presentation/widgets/app_dialogs.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAudioPlayer extends Fake implements AudioPlayer {
  _RecordingAudioPlayer({this.throwOnPlay = false});

  final bool throwOnPlay;
  final List<(Source source, double? volume)> playCalls = [];
  int stopCalls = 0;
  PlayerState _state = PlayerState.stopped;

  List<String> get playedPaths => playCalls
      .map((e) => (e.$1 as AssetSource).path)
      .toList(growable: false);

  @override
  PlayerState get state => _state;

  @override
  Future<void> stop() async {
    stopCalls++;
    _state = PlayerState.stopped;
  }

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> setReleaseMode(ReleaseMode releaseMode) async {
    if (throwOnPlay) throw StateError('release mode failure');
  }

  @override
  Future<void> dispose() async {
    _state = PlayerState.disposed;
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
    if (throwOnPlay) throw StateError('audio asset missing');
    playCalls.add((source, volume));
    _state = PlayerState.playing;
  }
}

class _FakePantryRepository implements PantryRepository {
  _FakePantryRepository({List<PantryItem>? initial})
    : items = List.of(initial ?? const []);

  final List<PantryItem> items;
  bool throwOnSave = false;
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
  _FakeShoppingRepository({
    List<ShoppingItem>? initial,
    required this.pantry,
  }) : items = List.of(initial ?? const []);

  final List<ShoppingItem> items;
  final _FakePantryRepository pantry;

  @override
  Future<List<ShoppingItem>> getAll() async => List.of(items);

  @override
  Future<void> add(ShoppingItem item) async => items.add(item);

  @override
  Future<void> update(ShoppingItem item) async {
    final idx = items.indexWhere((e) => e.id == item.id);
    if (idx >= 0) items[idx] = item;
  }

  @override
  Future<void> delete(String id) async =>
      items.removeWhere((item) => item.id == id);

  @override
  Future<void> restoreDeleted(String id) async {}

  @override
  Future<String?> markBought(String id) async {
    final idx = items.indexWhere((e) => e.id == id);
    if (idx < 0) return null;
    final bought = items.removeAt(idx);
    final pIdx = pantry.items.indexWhere(
      (p) => p.name.toLowerCase() == bought.name.toLowerCase(),
    );
    if (pIdx >= 0) {
      final prev = pantry.items[pIdx];
      pantry.items[pIdx] = PantryItem(
        id: prev.id,
        name: prev.name,
        category: prev.category,
        quantity: (prev.quantity ?? 0) + (bought.quantity ?? 1),
        unit: prev.unit,
        location: prev.location,
        ingredientId: prev.ingredientId,
      );
    }
    return 'hist-$id';
  }
}

class _FakePurchaseHistoryRepository implements PurchaseHistoryRepository {
  _FakePurchaseHistoryRepository([List<PurchaseHistoryEntry>? initial])
    : entries = List.of(initial ?? const []);

  final List<PurchaseHistoryEntry> entries;

  @override
  Future<List<PurchaseHistoryEntry>> getAll() async => List.of(entries);

  @override
  Future<void> reversePurchase(String id) async {}

  @override
  Future<void> delete(String id) async =>
      entries.removeWhere((e) => e.id == id);

  @override
  Future<void> clearAll() async => entries.clear();
}

class _FakeDishRepository implements DishRepository {
  @override
  Future<List<Dish>> getAll() async => const [];

  @override
  Future<Map<String, String>> getAliases() async => const {};

  @override
  Future<List<AssumedBasic>> getAssumedBasics() async => const [];

  @override
  Future<void> setAssumedBasic(String ingredientId, bool enabled) async {}

  @override
  Future<List<CatalogIngredient>> getIngredientCatalog() async => const [];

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
    id: 'ing-user',
    name: name,
    category: category,
    defaultUnit: defaultUnit,
    source: 'user',
    aliases: aliases,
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

Widget _wrapTestApp(
  Widget home, {
  List<dynamic> overrides = const [],
}) {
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
    ExpirationNotifications.instance.setTestOverrides();
  });

  tearDown(() {
    ExpirationNotifications.instance.setTestOverrides();
  });

  group('12.1 Android Notification Permission Status & Delivery Prefs', () {
    testWidgets(
      'NotificationSettingsScreen reflects denied, OS-disabled, and granted states cleanly',
      (tester) async {
        // Case A: runtime denied -> shows Allow + Open Settings buttons.
        ExpirationNotifications.instance.setTestOverrides(
          permissionStatus: const AndroidNotificationStatus(
            supported: true,
            runtimeGranted: false,
            systemEnabled: false,
            permanentlyDenied: false,
          ),
        );
        await tester.pumpWidget(
          _wrapTestApp(
            const NotificationSettingsScreen(),
            overrides: [
              pantryRepositoryProvider.overrideWithValue(_FakePantryRepository()),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('android_notification_permission_card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('notif_allow_permission_button')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('notif_open_settings_button')),
          findsOneWidget,
        );

        // Case B: runtime granted but OS toggle turned off -> shows Open Settings only.
        ExpirationNotifications.instance.setTestOverrides(
          permissionStatus: const AndroidNotificationStatus(
            supported: true,
            runtimeGranted: true,
            systemEnabled: false,
            permanentlyDenied: false,
          ),
        );
        await tester.pumpWidget(
          _wrapTestApp(
            const NotificationSettingsScreen(
              key: ValueKey('notif_settings_b'),
            ),
            overrides: [
              pantryRepositoryProvider.overrideWithValue(_FakePantryRepository()),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('notif_allow_permission_button')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('notif_open_settings_button')),
          findsOneWidget,
        );

        // Case C: granted -> hides action buttons and shows enabled banner.
        ExpirationNotifications.instance.setTestOverrides(
          permissionStatus: const AndroidNotificationStatus(
            supported: true,
            runtimeGranted: true,
            systemEnabled: true,
            permanentlyDenied: false,
          ),
        );
        await tester.pumpWidget(
          _wrapTestApp(
            const NotificationSettingsScreen(
              key: ValueKey('notif_settings_c'),
            ),
            overrides: [
              pantryRepositoryProvider.overrideWithValue(_FakePantryRepository()),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.text(ExtL10n.of('es').tr('notifPermGrantedTitle')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('notif_open_settings_button')),
          findsNothing,
        );
      },
    );
  });

  group('12.2 & 12.3 Out-of-Stock Internal + Native Alerts & Cycle Control', () {
    testWidgets(
      'marking item out of stock creates internal & native alert once, blocks duplicates, resets on restock, and guards DB failure',
      (tester) async {
        final nativeDispatches = <Map<String, Object?>>[];
        var allowNative = true;
        ExpirationNotifications.instance.setTestOverrides(
          permissionStatus: const AndroidNotificationStatus(
            supported: true,
            runtimeGranted: true,
            systemEnabled: true,
            permanentlyDenied: false,
          ),
          outOfStockHook: ({
            required int id,
            required String channelId,
            required String channelName,
            required String channelDescription,
            required String title,
            required String body,
            required String payload,
          }) async {
            if (!allowNative) return false;
            nativeDispatches.add({
              'id': id,
              'channelId': channelId,
              'title': title,
              'body': body,
              'payload': payload,
            });
            return true;
          },
        );

        final player = _RecordingAudioPlayer();
        final sounds = SoundEffects(player: player);
        await sounds.initialize();

        const initialItem = PantryItem(
          id: 'p-milk',
          name: 'Leche Entera',
          category: 'lacteos',
          quantity: 2,
          unit: 'L',
        );
        final pantryRepo = _FakePantryRepository(initial: [initialItem]);
        final dishRepo = _FakeDishRepository();
        final shoppingRepo = _FakeShoppingRepository(pantry: pantryRepo);

        // Navigation router to verify notification tap opens /pantry cleanly.
        String? lastRoute;
        final router = GoRouter(
          initialLocation: '/',
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const PantryScreen(),
            ),
            GoRoute(
              path: '/notifications',
              builder: (_, _) => const NotificationsScreen(),
            ),
            GoRoute(
              path: '/pantry',
              builder: (_, _) {
                lastRoute = '/pantry';
                return const PantryScreen();
              },
            ),
            GoRoute(
              path: '/shopping',
              builder: (_, _) => const ShoppingScreen(),
            ),
            GoRoute(
              path: '/quick-catalog',
              builder: (_, _) => const SizedBox.shrink(),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              pantryRepositoryProvider.overrideWithValue(pantryRepo),
              shoppingRepositoryProvider.overrideWithValue(shoppingRepo),
              dishRepositoryProvider.overrideWithValue(dishRepo),
              soundEffectsProvider.overrideWithValue(sounds),
            ],
            child: MaterialApp.router(
              routerConfig: router,
              locale: const Locale('es'),
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Repository failure must emit ZERO notifications and play error sound.
        pantryRepo.throwOnSave = true;
        await tester.longPress(find.text('Leche Entera'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Marcar como agotado'));
        await tester.pumpAndSettle();

        expect(nativeDispatches, isEmpty);
        expect(player.playedPaths, contains('sounds/error.mp3'));
        player.playCalls.clear();
        pantryRepo.throwOnSave = false;

        // 2. Confirmed mark out-of-stock -> creates ONE internal alert + ONE native alert + plays notification.mp3.
        await tester.longPress(find.text('Leche Entera'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Marcar como agotado'));
        await tester.pumpAndSettle();

        expect(pantryRepo.items.single.quantity, 0);
        expect(nativeDispatches, hasLength(1));
        expect(nativeDispatches.single['channelId'], 'stock_alerts');
        expect(nativeDispatches.single['title'], 'Producto agotado');
        expect(
          nativeDispatches.single['body'],
          'El producto "Leche Entera" ha sido marcado como agotado',
        );
        expect(nativeDispatches.single['payload'], 'pantry:p-milk');
        expect(player.playedPaths, contains('sounds/notification.mp3'));
        nativeDispatches.clear();
        player.playCalls.clear();

        // 3. Re-editing an ALREADY out-of-stock item must NOT duplicate notifications!
        await tester.longPress(find.text('Leche Entera'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Editar cantidad'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).last, '0');
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pumpAndSettle();

        expect(nativeDispatches, isEmpty);
        expect(player.playedPaths.contains('sounds/notification.mp3'), isFalse);

        // 4. Open NotificationsScreen -> shows «Producto agotado» card + clicking navigates to /pantry.
        router.push('/notifications');
        await tester.pumpAndSettle();
        expect(find.text('Producto agotado'), findsOneWidget);
        expect(
          find.text('El producto "Leche Entera" ha sido marcado como agotado'),
          findsOneWidget,
        );

        await tester.tap(find.text('Producto agotado'));
        await tester.pumpAndSettle();
        expect(lastRoute, '/pantry');

        // 5. Restock item to qty 3 -> mark out of stock again -> creates a brand-new cycle alert.
        await tester.longPress(find.text('Leche Entera'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Editar cantidad'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).last, '3');
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pumpAndSettle();
        expect(pantryRepo.items.single.quantity, 3);
        expect(nativeDispatches, isEmpty);

        // Even if OS notification permission is revoked, internal alert works and native fails gracefully.
        allowNative = false;
        await tester.longPress(find.text('Leche Entera'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Marcar como agotado'));
        await tester.pumpAndSettle();

        expect(nativeDispatches, isEmpty);
        final element = tester.element(find.byType(PantryScreen));
        final container = ProviderScope.containerOf(element);
        final events = container.read(notificationInboxProvider).outOfStockEvents;
        expect(events.where((e) => e.itemId == 'p-milk').length, 2);
      },
    );

    test(
      'NotificationInboxNotifier persists cycles cleanly across reload and Shopping purchase resets cycle',
      () async {
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getKeys(), isEmpty);

        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(notificationInboxProvider.notifier);
        final first = await notifier.recordOutOfStock(
          itemId: 'i1',
          itemName: 'Arroz',
          at: DateTime(2026, 12, 8, 10, 30),
        );
        expect(first, isNotNull);
        expect(first!.createdAt, DateTime(2026, 12, 8, 10, 30));

        // Duplicate while cycle is active returns null.
        final dup = await notifier.recordOutOfStock(
          itemId: 'i1',
          itemName: 'Arroz',
        );
        expect(dup, isNull);

        // Reload in fresh container preserves event & timestamp.
        final freshContainer = ProviderContainer();
        addTearDown(freshContainer.dispose);
        await freshContainer
            .read(notificationInboxProvider.notifier)
            .ensureLoaded();
        final loaded =
            freshContainer.read(notificationInboxProvider).outOfStockEvents;
        expect(loaded, hasLength(1));
        expect(loaded.single.createdAt, DateTime(2026, 12, 8, 10, 30));
        expect(loaded.single.isActiveCycle, isTrue);

        // Restocking closes cycle cleanly so next depletion emits a second alert.
        await freshContainer
            .read(notificationInboxProvider.notifier)
            .markRestocked('i1');
        final second = await freshContainer
            .read(notificationInboxProvider.notifier)
            .recordOutOfStock(itemId: 'i1', itemName: 'Arroz');
        expect(second, isNotNull);
      },
    );

    testWidgets(
      'marking matching shopping item bought resets active out-of-stock cycle in NotificationInboxNotifier',
      (tester) async {
        final player = _RecordingAudioPlayer();
        final sounds = SoundEffects(player: player);
        await sounds.initialize();
        final pantryRepo = _FakePantryRepository(
          initial: const [
            PantryItem(
              id: 'p-milk',
              name: 'Leche Entera',
              category: 'lacteos',
              quantity: 0,
              unit: 'L',
            ),
          ],
        );
        final shoppingRepo = _FakeShoppingRepository(
          pantry: pantryRepo,
          initial: const [
            ShoppingItem(
              id: 's-milk',
              name: 'Leche Entera',
              quantity: 2,
              unit: 'L',
            ),
          ],
        );
        final historyRepo = _FakePurchaseHistoryRepository();
        final dishRepo = _FakeDishRepository();

        await tester.pumpWidget(
          _wrapTestApp(
            const ShoppingScreen(),
            overrides: [
              pantryRepositoryProvider.overrideWithValue(pantryRepo),
              shoppingRepositoryProvider.overrideWithValue(shoppingRepo),
              purchaseHistoryRepositoryProvider.overrideWithValue(historyRepo),
              dishRepositoryProvider.overrideWithValue(dishRepo),
              soundEffectsProvider.overrideWithValue(sounds),
            ],
          ),
        );
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(ShoppingScreen)),
        );
        await container
            .read(notificationInboxProvider.notifier)
            .recordOutOfStock(itemId: 'p-milk', itemName: 'Leche Entera');
        expect(
          container
              .read(notificationInboxProvider)
              .outOfStockEvents
              .where((e) => e.itemId == 'p-milk' && e.isActiveCycle),
          hasLength(1),
        );

        await tester.tap(find.byTooltip('Comprado'));
        await tester.pumpAndSettle();

        expect(pantryRepo.items.single.quantity, 2);
        expect(
          container
              .read(notificationInboxProvider)
              .outOfStockEvents
              .where((e) => e.itemId == 'p-milk' && e.isActiveCycle),
          isEmpty,
        );
        expect(player.playedPaths, contains('sounds/sucess.mp3'));
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  });

  group('12.4 Global Sound System, Assets & Preferences Persistence', () {
    test('all 7 bundled audio asset files physically exist and are non-empty', () {
      for (final sound in AlacenaSound.values) {
        final relPath = SoundEffects.assetPaths[sound];
        expect(relPath, isNotNull, reason: 'Missing mapping for $sound');
        final file = File('assets/$relPath');
        expect(
          file.existsSync(),
          isTrue,
          reason: 'Audio file assets/$relPath missing',
        );
        expect(
          file.lengthSync(),
          greaterThan(100),
          reason: 'Audio file assets/$relPath is empty',
        );
      }
    });

    test('disabling global sounds mutes all effects while preserving per-sound preferences', () async {
      final player = _RecordingAudioPlayer();
      final sounds = SoundEffects(player: player);
      await sounds.initialize();
      await sounds.setSoundEnabled(AlacenaSound.click, false);
      await sounds.setSoundEnabled(AlacenaSound.popup, true);
      await sounds.setEnabled(false);

      await sounds.play(AlacenaSound.popup);
      expect(player.playCalls, isEmpty);

      // Re-instantiate -> preferences must persist accurately.
      final reloadedPlayer = _RecordingAudioPlayer();
      final reloaded = SoundEffects(player: reloadedPlayer);
      await reloaded.initialize();
      expect(reloaded.enabled, isFalse);
      expect(reloaded.isSoundEnabled(AlacenaSound.click), isFalse);
      expect(reloaded.isSoundEnabled(AlacenaSound.popup), isTrue);

      await reloaded.setEnabled(true);
      await reloaded.play(AlacenaSound.click);
      expect(reloadedPlayer.playCalls, isEmpty);
      await reloaded.play(AlacenaSound.popup);
      expect(reloadedPlayer.playedPaths, ['sounds/pop_up.wav']);
    });

    test('failing audio playback degrades gracefully without throwing', () async {
      final brokenPlayer = _RecordingAudioPlayer(throwOnPlay: true);
      final sounds = SoundEffects(player: brokenPlayer);
      await sounds.initialize();
      await expectLater(sounds.play(AlacenaSound.success), completes);
      await expectLater(sounds.play(AlacenaSound.error), completes);
      await expectLater(sounds.dispose(), completes);
    });

    testWidgets(
      'SoundSettingsScreen exposes global switch, slider, and all 7 sound toggles',
      (tester) async {
        final player = _RecordingAudioPlayer();
        final sounds = SoundEffects(player: player);
        await sounds.initialize();

        await tester.pumpWidget(
          _wrapTestApp(
            const SoundSettingsScreen(),
            overrides: [soundEffectsProvider.overrideWithValue(sounds)],
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('sound_global_switch')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('sound_volume_slider')),
          findsOneWidget,
        );
        for (final sound in AlacenaSound.values) {
          final tile = find.byKey(ValueKey('sound_toggle_${sound.name}'));
          await tester.scrollUntilVisible(tile, 120);
          expect(tile, findsOneWidget, reason: 'Missing toggle for $sound');
        }
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets('confirmation dialogs play pop_up.wav cleanly when opened', (
      tester,
    ) async {
      final player = _RecordingAudioPlayer();
      final sounds = SoundEffects(player: player);
      await sounds.initialize();

      await tester.pumpWidget(
        _wrapTestApp(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                showAppConfirmDialog(
                  context,
                  title: 'Confirmar',
                  message: 'Mensaje',
                  cancelLabel: 'Cancelar',
                  confirmLabel: 'Aceptar',
                );
              },
              child: const Text('OpenDialog'),
            ),
          ),
          overrides: [soundEffectsProvider.overrideWithValue(sounds)],
        ),
      );
      await tester.tap(find.text('OpenDialog'));
      await tester.pumpAndSettle();
      expect(player.playedPaths, contains('sounds/pop_up.wav'));
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('12.5 Purchase History Export JSON & TXT Audio Verification', () {
    final sampleEntries = <PurchaseHistoryEntry>[
      PurchaseHistoryEntry(
        id: 'h1',
        product: 'Café Molido',
        quantity: 2,
        unit: 'kg',
        category: 'bebidas',
        purchasedAt: DateTime(2026, 12, 8, 9, 15),
        shoppingItemId: 'shop-1',
        pantryItemId: 'pantry-coffee',
        pantryCreated: true,
        quantityAdded: 2,
        pantryUpdatedAt: '2026-12-08T09:15:00.000Z',
        priceCents: 450,
        currency: 'USD',
      ),
    ];

    testWidgets(
      'JSON and TXT exports play sucess.mp3 ONCE only on completed export, never on cancel, and error.mp3 on failure',
      (tester) async {
        var fakeNow = DateTime(2026, 12, 8, 10, 0);
        final player = _RecordingAudioPlayer();
        final sounds = SoundEffects(player: player, clock: () => fakeNow);
        await sounds.initialize();

        final captured = <Map<String, String>>[];
        var exportBehavior = 'ok';

        Future<bool> fakeExporter({
          required String fileName,
          required String content,
          required String mimeType,
          required String dialogTitle,
          required String shareSubject,
        }) async {
          if (exportBehavior == 'throw') {
            throw FileSystemException('disk full', fileName);
          }
          if (exportBehavior == 'cancel') {
            return false;
          }
          captured.add({
            'fileName': fileName,
            'content': content,
            'mimeType': mimeType,
          });
          return true;
        }

        await tester.pumpWidget(
          _wrapTestApp(
            const PurchaseHistoryScreen(),
            overrides: [
              purchaseHistoryRepositoryProvider.overrideWithValue(
                _FakePurchaseHistoryRepository(sampleEntries),
              ),
              purchaseHistoryExporterProvider.overrideWithValue(fakeExporter),
              soundEffectsProvider.overrideWithValue(sounds),
            ],
          ),
        );
        await tester.pumpAndSettle();

        // 1. Export JSON -> valid JSON & ONE sucess.mp3!
        await tester.tap(find.byIcon(Icons.download_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Exportar JSON'));
        await tester.pumpAndSettle();

        expect(captured, hasLength(1));
        expect(captured.last['mimeType'], 'application/json');
        final decoded =
            jsonDecode(captured.last['content']!) as Map<String, Object?>;
        expect(decoded['app'], 'Alacena');
        expect((decoded['compras'] as List).length, 1);
        expect(
          player.playedPaths.where((p) => p == 'sounds/sucess.mp3').length,
          1,
        );
        player.playCalls.clear();

        // Advance deterministic clock past deduplication window before second export.
        fakeNow = fakeNow.add(const Duration(milliseconds: 250));
        await tester.pumpAndSettle();

        // 2. Export TXT -> non-empty TXT report & ONE sucess.mp3!
        await tester.tap(find.byIcon(Icons.download_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Exportar TXT'));
        await tester.pumpAndSettle();

        expect(captured, hasLength(2));
        expect(captured.last['mimeType'], 'text/plain');
        expect(captured.last['content'], contains('Café Molido'));
        expect(
          player.playedPaths.where((p) => p == 'sounds/sucess.mp3').length,
          1,
        );
        player.playCalls.clear();

        // 3. Cancel export -> ZERO sucess.mp3 and ZERO error.mp3!
        exportBehavior = 'cancel';
        fakeNow = fakeNow.add(const Duration(milliseconds: 250));
        await tester.tap(find.byIcon(Icons.download_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Exportar JSON'));
        await tester.pumpAndSettle();

        expect(
          player.playedPaths.where((p) => p == 'sounds/sucess.mp3'),
          isEmpty,
        );
        expect(
          player.playedPaths.where((p) => p == 'sounds/error.mp3'),
          isEmpty,
        );
        player.playCalls.clear();

        // 4. Fail export -> plays error.mp3 cleanly, ZERO sucess.mp3!
        exportBehavior = 'throw';
        fakeNow = fakeNow.add(const Duration(milliseconds: 250));
        await tester.tap(find.byIcon(Icons.download_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Exportar TXT'));
        await tester.pumpAndSettle();

        expect(
          player.playedPaths.where((p) => p == 'sounds/sucess.mp3'),
          isEmpty,
        );
        expect(
          player.playedPaths.where((p) => p == 'sounds/error.mp3').length,
          1,
        );

        // 5. With global sound disabled -> completed export emits ZERO audio calls!
        await sounds.setEnabled(false);
        exportBehavior = 'ok';
        player.playCalls.clear();
        fakeNow = fakeNow.add(const Duration(milliseconds: 250));
        await tester.tap(find.byIcon(Icons.download_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Exportar JSON'));
        await tester.pumpAndSettle();
        expect(player.playCalls, isEmpty);
      },
    );
  });

  group('12.6 Appliances Optional Marca Field & Search', () {
    test('UserAppliance omits null/blank brand and parses legacy JSON cleanly', () {
      const noBrand = UserAppliance(applianceId: 'air_fryer');
      expect(noBrand.brand, isNull);
      expect(noBrand.toJson().containsKey('brand'), isFalse);

      final legacy = UserAppliance.fromJson(const {
        'applianceId': 'blender',
        'quantity': 1,
      });
      expect(legacy.brand, isNull);

      final withBrand = legacy.copyWith(brand: 'Oster');
      expect(withBrand.brand, 'Oster');
      expect(withBrand.toJson()['brand'], 'Oster');

      final cleared = withBrand.copyWith(clearBrand: true);
      expect(cleared.brand, isNull);
      expect(cleared.toJson().containsKey('brand'), isFalse);
    });

    testWidgets(
      'AppliancesScreen creates with/without optional brand, edits/clears brand, persists & searches by brand',
      (tester) async {
        final player = _RecordingAudioPlayer();
        final sounds = SoundEffects(player: player);
        await sounds.initialize();
        final dishRepo = _FakeDishRepository();

        await tester.pumpWidget(
          _wrapTestApp(
            const AppliancesScreen(),
            overrides: [
              dishRepositoryProvider.overrideWithValue(dishRepo),
              soundEffectsProvider.overrideWithValue(sounds),
            ],
          ),
        );
        await tester.pumpAndSettle();

        // Switch to "Mis equipos" tab.
        await tester.tap(find.text('Mis equipos'));
        await tester.pumpAndSettle();

        // 1. Open Register FAB -> submit without selecting mandatory appliance -> blocked + error sound.
        await tester.tap(find.byKey(const ValueKey('register_appliance_fab')));
        await tester.pumpAndSettle();
        player.playCalls.clear();
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pumpAndSettle();

        expect(
          find.text(ExtL10n.of('es').tr('selectApplianceRequired')),
          findsOneWidget,
        );
        expect(player.playedPaths, contains('sounds/error.mp3'));

        // 2. Select Air Fryer and enter brand 'Daewoo' -> save -> creates card with brand chip.
        final firstAppliance = kKitchenAppliancesCatalog.first;
        await tester.tap(find.byKey(const ValueKey('appliance_type_dropdown')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(firstAppliance.nameEs).last);
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('appliance_brand_field')),
          'Daewoo',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pumpAndSettle();

        expect(find.text('Daewoo'), findsOneWidget);

        // 3. Register second appliance WITHOUT brand -> saves null (NEVER "Sin marca").
        final secondAppliance = kKitchenAppliancesCatalog[1];
        await tester.tap(find.byKey(const ValueKey('register_appliance_fab')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('appliance_type_dropdown')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(secondAppliance.nameEs).last);
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pumpAndSettle();

        final element = tester.element(find.byType(AppliancesScreen));
        final container = ProviderScope.containerOf(element);
        final owned = container.read(userAppliancesProvider);
        expect(owned, hasLength(2));
        expect(
          owned.firstWhere((a) => a.applianceId == firstAppliance.id).brand,
          'Daewoo',
        );
        expect(
          owned.firstWhere((a) => a.applianceId == secondAppliance.id).brand,
          isNull,
        );
        expect(find.textContaining('Sin marca'), findsNothing);

        // 4. Search by brand finds Daewoo card and hides unbranded card.
        await tester.enterText(
          find.byKey(const ValueKey('my_appliances_search_field')),
          'Daewoo',
        );
        await tester.pumpAndSettle();
        expect(find.text(firstAppliance.nameEs), findsOneWidget);
        expect(find.text(secondAppliance.nameEs), findsNothing);
        await tester.enterText(
          find.byKey(const ValueKey('my_appliances_search_field')),
          '',
        );
        await tester.pumpAndSettle();

        // 5. Edit first appliance brand -> 'Tecnomaster', then clear brand -> null!
        await tester.tap(
          find.byKey(ValueKey('edit_appliance_${firstAppliance.id}')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('appliance_brand_field')),
          'Tecnomaster',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pumpAndSettle();
        expect(find.text('Tecnomaster'), findsOneWidget);

        await tester.tap(
          find.byKey(ValueKey('edit_appliance_${firstAppliance.id}')),
        );
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('appliance_brand_field')),
          '   ',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
        await tester.pumpAndSettle();
        expect(find.text('Tecnomaster'), findsNothing);

        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();

        // Reload fresh container -> brand stays cleared (null).
        await tester.runAsync(() async {
          final freshContainer = ProviderContainer();
          addTearDown(freshContainer.dispose);
          freshContainer.read(userAppliancesProvider);
          await Future<void>.delayed(const Duration(milliseconds: 50));
          final reloaded = freshContainer.read(userAppliancesProvider);
          expect(
            reloaded
                .firstWhere((a) => a.applianceId == firstAppliance.id)
                .brand,
            isNull,
          );
        });
      },
    );
  });
}
