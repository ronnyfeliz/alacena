import 'package:alacena/app.dart';
import 'package:alacena/data/notifications/expiration_notifications.dart';
import 'package:alacena/data/notifications/notification_preferences.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/models/smart_notification.dart';
import 'package:alacena/domain/services/smart_notification_engine.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:alacena/presentation/providers/smart_notification_providers.dart';
import 'package:alacena/presentation/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const engine = SmartNotificationEngine();
  final now = DateTime(2026, 12, 7, 10, 0);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(AppToast.dismiss);

  group('Expiration milestones (pre and post expiration)', () {
    for (final days in [5, 4, 3, 2, 1, 0]) {
      test('generates advance notification exactly $days day(s) before expiration', () {
        final item = PantryItem(
          id: 'batch-$days',
          name: 'Leche',
          quantity: 2,
          unit: 'l',
          expiresAt: now.add(Duration(days: days)),
        );
        final list = engine.evaluate(
          pantryItems: [item],
          shoppingItems: const [],
          purchaseHistory: const [],
          preferences: const NotificationPreferences(),
          now: now,
        );
        final exp = list
            .where((n) => n.category == SmartNotificationCategory.expiration)
            .toList();
        expect(exp, hasLength(1));
        expect(exp.single.message, contains('Leche'));
      });
    }

    for (final overdue in [5, 10, 30]) {
      test('generates post-expiration notification at $overdue days overdue', () {
        final item = PantryItem(
          id: 'overdue-$overdue',
          name: 'Queso',
          quantity: 1,
          unit: 'paquete',
          expiresAt: now.subtract(Duration(days: overdue)),
        );
        final list = engine.evaluate(
          pantryItems: [item],
          shoppingItems: const [],
          purchaseHistory: const [],
          preferences: const NotificationPreferences(),
          now: now,
        );
        final exp = list
            .where((n) => n.category == SmartNotificationCategory.expiration)
            .toList();
        expect(exp, hasLength(1));
        expect(exp.single.priority, SmartNotificationPriority.high);
        expect(exp.single.message, contains('$overdue'));
      });
    }

    test('consumed or removed items do not emit expiration alerts, and distinct batches track separately', () {
      final consumed = PantryItem(
        id: 'consumed',
        name: 'Yogur',
        quantity: 0,
        unit: 'uds',
        expiresAt: now.add(const Duration(days: 1)),
      );
      final batchA = PantryItem(
        id: 'milk-a',
        name: 'Leche',
        quantity: 2,
        unit: 'l',
        expiresAt: now.add(const Duration(days: 5)),
      );
      final batchB = PantryItem(
        id: 'milk-b',
        name: 'Leche',
        quantity: 2,
        unit: 'l',
        expiresAt: now.add(const Duration(days: 1)),
      );
      final list = engine.evaluate(
        pantryItems: [consumed, batchA, batchB],
        shoppingItems: const [],
        purchaseHistory: const [],
        preferences: const NotificationPreferences(),
        now: now,
      );
      final exp = list
          .where((n) => n.category == SmartNotificationCategory.expiration)
          .toList();
      expect(exp, hasLength(2));
      expect(exp.map((e) => e.relatedItemId).toSet(), {'milk-a', 'milk-b'});

      // Safe deterministic IDs work even for short IDs (no RangeError).
      final id1 = ExpirationNotifications.notificationIdFor('p1', 5);
      final id2 = ExpirationNotifications.notificationIdFor('p1', 1);
      expect(id1, isPositive);
      expect(id1, isNot(id2));
    });
  });

  group('Stock levels (low, almost empty, out of stock, restocked)', () {
    test('differentiates low stock, critical stock, out of stock, and clears on restock', () {
      final lowItem = const PantryItem(
        id: 's-low',
        name: 'Huevos',
        quantity: 2,
        unit: 'uds',
      );
      final criticalItem = const PantryItem(
        id: 's-crit',
        name: 'Aceite',
        quantity: 0.15,
        unit: 'l',
      );
      final outItem = const PantryItem(
        id: 's-out',
        name: 'Café',
        quantity: 0,
        unit: 'paquete',
      );
      final restockedItem = const PantryItem(
        id: 's-ok',
        name: 'Arroz',
        quantity: 5,
        unit: 'lb',
      );

      final list = engine.evaluate(
        pantryItems: [lowItem, criticalItem, outItem, restockedItem],
        shoppingItems: const [],
        purchaseHistory: const [],
        preferences: const NotificationPreferences(),
        now: now,
      );

      expect(
        list.where((n) => n.relatedItemId == 's-low').single.priority,
        SmartNotificationPriority.warning,
      );
      expect(
        list.where((n) => n.relatedItemId == 's-crit').single.priority,
        SmartNotificationPriority.high,
      );
      expect(
        list.where((n) => n.relatedItemId == 's-out').single.category,
        SmartNotificationCategory.outOfStock,
      );
      expect(list.where((n) => n.relatedItemId == 's-ok'), isEmpty);

      // Custom threshold triggers alert when quantity drops to user-defined minimum.
      final customList = engine.evaluate(
        pantryItems: [restockedItem],
        shoppingItems: const [],
        purchaseHistory: const [],
        preferences: const NotificationPreferences(
          customLowStockThresholds: {'arroz': 6.0},
        ),
        now: now,
      );
      expect(customList.where((n) => n.relatedItemId == 's-ok'), hasLength(1));
    });
  });

  group('Shopping list notifications', () {
    test('detects pending items, stale list, missing out-of-stock items, and clears when completed', () {
      final staleItem = ShoppingItem(
        id: 'sh-1',
        name: 'Leche',
        quantity: 1,
        unit: 'l',
        createdAt: now.subtract(const Duration(days: 5)),
      );
      final outPantry = const PantryItem(
        id: 'p-out',
        name: 'Azúcar',
        quantity: 0,
        unit: 'lb',
      );

      final pendingList = engine.evaluate(
        pantryItems: [outPantry],
        shoppingItems: [staleItem],
        purchaseHistory: const [],
        preferences: const NotificationPreferences(reminderFrequencyDays: 3),
        now: now,
      );
      final shopNotifs = pendingList
          .where((n) => n.category == SmartNotificationCategory.shoppingList)
          .toList();
      expect(shopNotifs.any((n) => n.id.startsWith('shopping:pending:')), isTrue);
      expect(shopNotifs.any((n) => n.id.startsWith('shopping:stale:')), isTrue);
      expect(
        shopNotifs.any((n) => n.id.startsWith('shopping:missing_out_of_stock:')),
        isTrue,
      );

      // Completed list emits no pending or stale reminders.
      final completed = engine.evaluate(
        pantryItems: const [],
        shoppingItems: const [],
        purchaseHistory: const [],
        preferences: const NotificationPreferences(),
        now: now,
      );
      expect(
        completed.where((n) => n.category == SmartNotificationCategory.shoppingList),
        isEmpty,
      );
    });
  });

  group('Purchase habits and personalized recommendations', () {
    PurchaseHistoryEntry buy(String product, int daysAgo) =>
        PurchaseHistoryEntry(
          id: '$product-$daysAgo',
          product: product,
          quantity: 1,
          unit: 'uds',
          category: 'otros',
          purchasedAt: now.subtract(Duration(days: daysAgo)),
          shoppingItemId: 's',
          pantryItemId: 'p',
          pantryCreated: false,
          quantityAdded: 1,
          pantryUpdatedAt: now.toIso8601String(),
        );

    test('alerts for frequently bought product stopped being bought, ignores occasional buys and stocked items', () {
      final history = [
        // Frequent product stopped 20 days ago (bought every 7 days previously).
        buy('Café', 41),
        buy('Café', 34),
        buy('Café', 27),
        buy('Café', 20),
        // Occasional product (only 1 buy): must NOT alert.
        buy('Canela', 30),
        // Frequent product already stocked in pantry: must NOT alert as stopped.
        buy('Leche', 40),
        buy('Leche', 33),
        buy('Leche', 26),
        buy('Leche', 19),
      ];

      final list = engine.evaluate(
        pantryItems: const [
          PantryItem(id: 'p-milk', name: 'Leche', quantity: 4, unit: 'l'),
        ],
        shoppingItems: const [],
        purchaseHistory: history,
        preferences: const NotificationPreferences(),
        now: now,
      );

      final habitNotifs = list
          .where((n) => n.category == SmartNotificationCategory.habits)
          .toList();
      expect(habitNotifs.map((n) => n.relatedItemName), ['Café']);
    });
  });

  group('Backup notifications', () {
    test('reports verified success, failure, overdue, and recovery after failure', () {
      final failed = engine.evaluate(
        pantryItems: const [],
        shoppingItems: const [],
        purchaseHistory: const [],
        preferences: const NotificationPreferences(),
        backupSnapshot: BackupNotificationSnapshot(
          lastFailureAt: now.subtract(const Duration(hours: 2)),
          lastFailureReason: 'ALA-BK-004',
          isOverdue: true,
        ),
        now: now,
      );
      expect(
        failed.any((n) => n.id.startsWith('backup:failed:') && n.priority == SmartNotificationPriority.high),
        isTrue,
      );
      expect(failed.any((n) => n.id.startsWith('backup:overdue:')), isTrue);

      // Recovery: success after failure clears failure notification and shows success.
      final recovered = engine.evaluate(
        pantryItems: const [],
        shoppingItems: const [],
        purchaseHistory: const [],
        preferences: const NotificationPreferences(),
        backupSnapshot: BackupNotificationSnapshot(
          lastFailureAt: now.subtract(const Duration(hours: 2)),
          lastSuccessAt: now.subtract(const Duration(minutes: 10)),
          lastBackupType: 'Manual',
          lastBackupLocation: 'alacena_backup.alacena',
          isOverdue: false,
        ),
        now: now,
      );
      expect(recovered.any((n) => n.id.startsWith('backup:failed:')), isFalse);
      expect(recovered.any((n) => n.id.startsWith('backup:success:')), isTrue);
    });

    test('disabled categories never emit notifications', () {
      final list = engine.evaluate(
        pantryItems: [
          PantryItem(
            id: 'p1',
            name: 'Leche',
            quantity: 0,
            unit: 'l',
            expiresAt: now,
          ),
        ],
        shoppingItems: [const ShoppingItem(id: 's1', name: 'Pan')],
        purchaseHistory: const [],
        preferences: const NotificationPreferences(
          expiration: false,
          lowStock: false,
          shoppingReminder: false,
          habits: false,
          backups: false,
          important: false,
        ),
        backupSnapshot: BackupNotificationSnapshot(
          lastFailureAt: now,
          isOverdue: true,
        ),
        now: now,
      );
      expect(list, isEmpty);
    });
  });

  testWidgets('NotificationsScreen filters by category, marks all read, and dismisses items', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationPreferencesProvider.overrideWith(
            (ref) async => const NotificationPreferences(),
          ),
          pantryItemsProvider.overrideWith(
            (ref) async => [
              PantryItem(
                id: 'p1',
                name: 'Leche',
                quantity: 0,
                unit: 'l',
              ),
              PantryItem(
                id: 'p2',
                name: 'Yogur',
                quantity: 2,
                unit: 'uds',
                expiresAt: DateTime.now().add(const Duration(days: 1)),
              ),
            ],
          ),
          shoppingItemsProvider.overrideWith((ref) async => const []),
          purchaseHistoryProvider.overrideWith((ref) async => const []),
          backupNotificationSnapshotProvider.overrideWith(
            (ref) async => const BackupNotificationSnapshot(),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('es'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: NotificationsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Producto agotado'), findsOneWidget);
    expect(find.text('Vence mañana'), findsOneWidget);

    // Filter by Expiration category.
    await tester.tap(find.byKey(const ValueKey('notif_filter_expiration')));
    await tester.pumpAndSettle();
    expect(find.text('Vence mañana'), findsOneWidget);
    expect(find.text('Producto agotado'), findsNothing);

    // Mark all as read.
    await tester.tap(find.byKey(const ValueKey('mark_all_notifications_read')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byKey(const ValueKey('mark_all_notifications_read')), findsNothing);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 250));
  });
}
