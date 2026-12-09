import 'package:intl/intl.dart';

import '../../data/notifications/notification_preferences.dart';
import '../../l10n/ext_localizations.dart';
import '../models.dart';
import '../models/smart_notification.dart';
import 'pantry_filter.dart';

/// Centralized, deterministic smart notification engine.
///
/// Evaluates verifiable domain data (pantry expirations, stock levels,
/// shopping lists, purchase history habits, and real backup status) with
/// strict per-event deduplication and full preference enforcement.
class SmartNotificationEngine {
  const SmartNotificationEngine();

  /// Exact day offsets before expiration that trigger advance alerts.
  static const List<int> preExpirationDays = [5, 4, 3, 2, 1, 0];

  /// Exact day offsets after expiration that trigger overdue alerts.
  static const List<int> postExpirationDays = [-5, -10, -30];

  /// All scheduled expiration milestones (positive = before, negative = after).
  static const List<int> allExpirationMilestones = [
    5,
    4,
    3,
    2,
    1,
    0,
    -5,
    -10,
    -30,
  ];

  /// Evaluates all enabled domains and returns a deduplicated, prioritized
  /// list of [SmartNotification]s.
  List<SmartNotification> evaluate({
    required List<PantryItem> pantryItems,
    required List<ShoppingItem> shoppingItems,
    required List<PurchaseHistoryEntry> purchaseHistory,
    required NotificationPreferences preferences,
    BackupNotificationSnapshot? backupSnapshot,
    List<OutOfStockNotificationEvent> outOfStockEvents = const [],
    DateTime? now,
    String locale = 'es',
    Set<String> readIds = const {},
    Set<String> dismissedIds = const {},
  }) {
    if (!preferences.enabled) return const [];

    final current = now ?? DateTime.now();
    final ext = ExtL10n.of(locale);
    final generated = <String, SmartNotification>{};

    void add(SmartNotification notification) {
      if (dismissedIds.contains(notification.id)) return;
      generated.putIfAbsent(
        notification.id,
        () => notification.copyWith(isRead: readIds.contains(notification.id)),
      );
    }

    if (preferences.expiration) {
      _evaluateExpirations(
        pantryItems: pantryItems,
        now: current,
        ext: ext,
        locale: locale,
        add: add,
      );
    }

    final trackedOutOfStockItemIds = <String>{};
    if (preferences.lowStock) {
      for (final event in outOfStockEvents) {
        if (event.isActiveCycle) {
          trackedOutOfStockItemIds.add(event.itemId);
        }
        add(
          SmartNotification(
            id: event.id,
            title: ext.tr('productOutOfStockTitle'),
            message: ext.tr('productOutOfStockMessage', {
              'name': event.itemName,
            }),
            createdAt: event.createdAt,
            category: SmartNotificationCategory.outOfStock,
            priority: SmartNotificationPriority.high,
            action: SmartNotificationAction.openPantry,
            relatedItemId: event.itemId,
            relatedItemName: event.itemName,
          ),
        );
      }

      _evaluateStockLevels(
        pantryItems: pantryItems,
        shoppingItems: shoppingItems,
        preferences: preferences,
        trackedOutOfStockItemIds: trackedOutOfStockItemIds,
        now: current,
        ext: ext,
        add: add,
      );
    }

    if (preferences.shoppingReminder) {
      _evaluateShoppingList(
        pantryItems: pantryItems,
        shoppingItems: shoppingItems,
        purchaseHistory: purchaseHistory,
        preferences: preferences,
        now: current,
        ext: ext,
        add: add,
      );
    }

    if (preferences.habits) {
      _evaluateHabitsAndRecommendations(
        pantryItems: pantryItems,
        shoppingItems: shoppingItems,
        purchaseHistory: purchaseHistory,
        now: current,
        ext: ext,
        add: add,
      );
    }

    if (preferences.backups || preferences.important) {
      _evaluateBackups(
        snapshot: backupSnapshot,
        preferences: preferences,
        now: current,
        ext: ext,
        locale: locale,
        add: add,
      );
    }

    final list = generated.values.toList()
      ..sort((a, b) {
        final p = b.priority.index.compareTo(a.priority.index);
        if (p != 0) return p;
        return b.createdAt.compareTo(a.createdAt);
      });
    return list;
  }

  /// Resolves the exact default low-stock and almost-empty thresholds for an
  /// item, respecting any user-configured override.
  ({double low, double almostEmpty}) resolveStockThresholds(
    PantryItem item,
    NotificationPreferences preferences,
  ) {
    final normName = normalizePantrySearchText(item.name);
    final custom = preferences.customLowStockThresholds[normName];
    if (custom != null && custom > 0) {
      return (low: custom, almostEmpty: (custom * 0.35).clamp(0.1, custom));
    }
    final unit = normalizePantrySearchText(item.unit ?? '');
    if (unit == 'g' || unit == 'gr' || unit == 'ml') {
      return (low: 200.0, almostEmpty: 50.0);
    }
    if (unit == 'kg' || unit == 'l' || unit == 'lt' || unit == 'lb') {
      return (low: 0.5, almostEmpty: 0.2);
    }
    return (low: 2.0, almostEmpty: 1.0);
  }

  void _evaluateExpirations({
    required List<PantryItem> pantryItems,
    required DateTime now,
    required ExtL10n ext,
    required String locale,
    required void Function(SmartNotification) add,
  }) {
    final today = _calendarDay(now);

    for (final item in pantryItems) {
      final expiresAt = item.expiresAt;
      if (expiresAt == null) continue;
      // Consumed items (quantity == 0) should not emit expiration alerts.
      if (item.quantity != null && item.quantity! <= 0) continue;

      final expDay = _calendarDay(expiresAt);
      final deltaDays = expDay.difference(today).inDays;
      final dateLabel = _safeFormatDate(expiresAt, locale);

      if (preExpirationDays.contains(deltaDays)) {
        final id = 'exp:${item.id}:d$deltaDays:${_dayKey(expDay)}';
        final priority =
            deltaDays <= 1
                ? SmartNotificationPriority.high
                : SmartNotificationPriority.warning;
        final String title;
        final String message;
        if (deltaDays == 0) {
          title = ext.tr('snExpTodayTitle');
          message = ext.tr('snExpTodayMsg', {
            'item': item.name,
            'date': dateLabel,
          });
        } else if (deltaDays == 1) {
          title = ext.tr('snExpTomorrowTitle');
          message = ext.tr('snExpTomorrowMsg', {
            'item': item.name,
            'date': dateLabel,
          });
        } else {
          title = ext.tr('snExpInDaysTitle', {'days': deltaDays});
          message = ext.tr('snExpInDaysMsg', {
            'item': item.name,
            'days': deltaDays,
            'date': dateLabel,
          });
        }
        add(
          SmartNotification(
            id: id,
            title: title,
            message: message,
            createdAt: now,
            category: SmartNotificationCategory.expiration,
            priority: priority,
            action: SmartNotificationAction.openPantry,
            relatedItemId: item.id,
            relatedItemName: item.name,
          ),
        );
      } else if (postExpirationDays.contains(deltaDays)) {
        final overdueDays = -deltaDays;
        final id = 'exp:${item.id}:overdue$overdueDays:${_dayKey(expDay)}';
        final title = ext.tr('snExpOverdueTitle', {'days': overdueDays});
        final message = ext.tr('snExpOverdueMsg', {
          'item': item.name,
          'days': overdueDays,
          'date': dateLabel,
        });
        add(
          SmartNotification(
            id: id,
            title: title,
            message: message,
            createdAt: now,
            category: SmartNotificationCategory.expiration,
            priority: SmartNotificationPriority.high,
            action: SmartNotificationAction.openPantry,
            relatedItemId: item.id,
            relatedItemName: item.name,
          ),
        );
      }
    }
  }

  void _evaluateStockLevels({
    required List<PantryItem> pantryItems,
    required List<ShoppingItem> shoppingItems,
    required NotificationPreferences preferences,
    Set<String> trackedOutOfStockItemIds = const {},
    required DateTime now,
    required ExtL10n ext,
    required void Function(SmartNotification) add,
  }) {
    final shoppingNorm = shoppingItems
        .map((s) => normalizePantrySearchText(s.name))
        .toSet();

    for (final item in pantryItems) {
      final qty = item.quantity;
      if (qty == null) continue;
      final normName = normalizePantrySearchText(item.name);
      final onShopping = shoppingNorm.contains(normName);

      if (qty <= 0) {
        if (trackedOutOfStockItemIds.contains(item.id)) continue;
        add(
          SmartNotification(
            id: 'stock:${item.id}:out',
            title: ext.tr('productOutOfStockTitle'),
            message: ext.tr('productOutOfStockMessage', {'name': item.name}),
            createdAt: now,
            category: SmartNotificationCategory.outOfStock,
            priority: SmartNotificationPriority.high,
            action: onShopping
                ? SmartNotificationAction.openShopping
                : SmartNotificationAction.openPantry,
            relatedItemId: item.id,
            relatedItemName: item.name,
          ),
        );
        continue;
      }

      final thresholds = resolveStockThresholds(item, preferences);
      final qtyLabel = '${_fmtQty(qty)} ${ext.unitLabel(item.unit ?? '')}'
          .trim();
      if (qty <= thresholds.almostEmpty) {
        add(
          SmartNotification(
            id: 'stock:${item.id}:critical',
            title: ext.tr('snCriticalTitle'),
            message: ext.tr('snCriticalMsg', {
              'item': item.name,
              'qty': qtyLabel,
            }),
            createdAt: now,
            category: SmartNotificationCategory.lowStock,
            priority: SmartNotificationPriority.high,
            action: SmartNotificationAction.openPantry,
            relatedItemId: item.id,
            relatedItemName: item.name,
          ),
        );
      } else if (qty <= thresholds.low) {
        add(
          SmartNotification(
            id: 'stock:${item.id}:low',
            title: ext.tr('snLowTitle'),
            message: ext.tr('snLowMsg', {
              'item': item.name,
              'qty': qtyLabel,
            }),
            createdAt: now,
            category: SmartNotificationCategory.lowStock,
            priority: SmartNotificationPriority.warning,
            action: SmartNotificationAction.openPantry,
            relatedItemId: item.id,
            relatedItemName: item.name,
          ),
        );
      }
    }
  }

  void _evaluateShoppingList({
    required List<PantryItem> pantryItems,
    required List<ShoppingItem> shoppingItems,
    required List<PurchaseHistoryEntry> purchaseHistory,
    required NotificationPreferences preferences,
    required DateTime now,
    required ExtL10n ext,
    required void Function(SmartNotification) add,
  }) {
    final shoppingNorm = shoppingItems
        .map((s) => normalizePantrySearchText(s.name))
        .toSet();

    // 1. Out-of-stock pantry items not yet added to the shopping list.
    final missingFromList = pantryItems
        .where(
          (p) =>
              p.quantity != null &&
              p.quantity! <= 0 &&
              !shoppingNorm.contains(normalizePantrySearchText(p.name)),
        )
        .toList();
    if (missingFromList.isNotEmpty) {
      final names = missingFromList.take(2).map((e) => e.name).join(', ');
      add(
        SmartNotification(
          id: 'shopping:missing_out_of_stock:${missingFromList.length}',
          title: ext.tr('snMissingOutTitle'),
          message: ext.tr('snMissingOutMsg', {
            'count': missingFromList.length,
            'names': names,
          }),
          createdAt: now,
          category: SmartNotificationCategory.shoppingList,
          priority: SmartNotificationPriority.warning,
          action: SmartNotificationAction.openShopping,
        ),
      );
    }

    // If list is completed (empty), do not emit pending-list reminders.
    if (shoppingItems.isEmpty) return;

    final preview = shoppingItems.take(2).map((e) => e.name).join(' y ');
    add(
      SmartNotification(
        id: 'shopping:pending:${shoppingItems.length}',
        title: ext.tr('snPendingListTitle'),
        message: shoppingItems.length == 1
            ? ext.tr('snPendingOneMsg', {'item': shoppingItems.first.name})
            : ext.tr('snPendingManyMsg', {
                'count': shoppingItems.length,
                'preview': preview,
              }),
        createdAt: now,
        category: SmartNotificationCategory.shoppingList,
        priority: SmartNotificationPriority.info,
        action: SmartNotificationAction.openShopping,
      ),
    );

    // 2. Stale shopping list (no updates for >= reminderFrequencyDays).
    final dates = shoppingItems
        .map((s) => s.createdAt)
        .whereType<DateTime>()
        .toList();
    if (dates.isNotEmpty) {
      dates.sort();
      final latestUpdate = dates.last;
      final staleDays = _calendarDay(
        now,
      ).difference(_calendarDay(latestUpdate)).inDays;
      if (staleDays >= preferences.reminderFrequencyDays) {
        add(
          SmartNotification(
            id: 'shopping:stale:${_dayKey(latestUpdate)}',
            title: ext.tr('snStaleListTitle', {'days': staleDays}),
            message: ext.tr('snStaleListMsg', {
              'days': staleDays,
              'count': shoppingItems.length,
            }),
            createdAt: now,
            category: SmartNotificationCategory.shoppingList,
            priority: SmartNotificationPriority.warning,
            action: SmartNotificationAction.openShopping,
          ),
        );
      }
    }

    // 3. Pending items that match frequent purchases (>= 3 historical buys).
    final counts = <String, int>{};
    for (final entry in purchaseHistory) {
      final k = normalizePantrySearchText(entry.product);
      counts[k] = (counts[k] ?? 0) + 1;
    }
    final frequentPending = shoppingItems
        .where((s) => (counts[normalizePantrySearchText(s.name)] ?? 0) >= 3)
        .toList();
    if (frequentPending.isNotEmpty) {
      final names = frequentPending.take(2).map((e) => e.name).join(', ');
      add(
        SmartNotification(
          id: 'shopping:frequent_pending:${frequentPending.map((e) => e.id).join("_")}',
          title: ext.tr('snFrequentPendingTitle'),
          message: ext.tr('snFrequentPendingMsg', {'names': names}),
          createdAt: now,
          category: SmartNotificationCategory.shoppingList,
          priority: SmartNotificationPriority.info,
          action: SmartNotificationAction.openShopping,
        ),
      );
    }
  }

  void _evaluateHabitsAndRecommendations({
    required List<PantryItem> pantryItems,
    required List<ShoppingItem> shoppingItems,
    required List<PurchaseHistoryEntry> purchaseHistory,
    required DateTime now,
    required ExtL10n ext,
    required void Function(SmartNotification) add,
  }) {
    if (purchaseHistory.length < 3) return;

    // Group purchase dates by normalized product name.
    final byProduct = <String, List<PurchaseHistoryEntry>>{};
    for (final entry in purchaseHistory) {
      final key = normalizePantrySearchText(entry.product);
      if (key.isEmpty) continue;
      byProduct.putIfAbsent(key, () => []).add(entry);
    }

    // Map pantry stock to avoid alerting for products already stocked.
    final stockedInPantry = <String>{};
    for (final item in pantryItems) {
      if (item.quantity == null || item.quantity! > 1) {
        stockedInPantry.add(normalizePantrySearchText(item.name));
      }
    }
    final onShopping = shoppingItems
        .map((s) => normalizePantrySearchText(s.name))
        .toSet();

    final today = _calendarDay(now);

    for (final entry in byProduct.entries) {
      final key = entry.key;
      final records = List<PurchaseHistoryEntry>.of(entry.value)
        ..sort((a, b) => a.purchasedAt.compareTo(b.purchasedAt));
      // Require >= 3 historical purchases to establish a verifiable habit.
      if (records.length < 3) continue;

      final displayName = records.last.product;
      var totalIntervalDays = 0;
      var intervalCount = 0;
      for (var i = 1; i < records.length; i++) {
        final diff = _calendarDay(
          records[i].purchasedAt,
        ).difference(_calendarDay(records[i - 1].purchasedAt)).inDays;
        if (diff > 0) {
          totalIntervalDays += diff;
          intervalCount++;
        }
      }
      final avgInterval =
          intervalCount > 0 ? totalIntervalDays / intervalCount : 7.0;
      final daysSinceLast = today
          .difference(_calendarDay(records.last.purchasedAt))
          .inDays;

      // A. Frequent product stopped being bought (and not sufficiently stocked).
      final expectedGap = (avgInterval * 1.5).clamp(10.0, 60.0);
      if (daysSinceLast >= expectedGap &&
          !stockedInPantry.contains(key) &&
          !onShopping.contains(key)) {
        add(
          SmartNotification(
            id: 'habit:stopped:$key:${_dayKey(records.last.purchasedAt)}',
            title: ext.tr('snHabitStoppedTitle', {'item': displayName}),
            message: ext.tr('snHabitStoppedMsg', {
              'item': displayName,
              'avg': avgInterval.round(),
              'days': daysSinceLast,
            }),
            createdAt: now,
            category: SmartNotificationCategory.habits,
            priority: SmartNotificationPriority.warning,
            action: SmartNotificationAction.openShopping,
            relatedItemName: displayName,
          ),
        );
      }

      // B. Favorite / high-frequency product insight (>= 4 purchases).
      if (records.length >= 4 && daysSinceLast < expectedGap) {
        add(
          SmartNotification(
            id: 'personalized:favorite:$key:${records.length}',
            title: ext.tr('snHabitFavoriteTitle'),
            message: ext.tr('snHabitFavoriteMsg', {
              'item': displayName,
              'count': records.length,
            }),
            createdAt: now,
            category: SmartNotificationCategory.personalized,
            priority: SmartNotificationPriority.info,
            action: SmartNotificationAction.openPantry,
            relatedItemName: displayName,
          ),
        );
      }
    }

    // C. Co-purchase pattern recommendation (products bought on the same day >= 3 times).
    final byDay = <String, Set<String>>{};
    final displayByKey = <String, String>{};
    for (final entry in purchaseHistory) {
      final k = normalizePantrySearchText(entry.product);
      if (k.isEmpty) continue;
      displayByKey[k] = entry.product;
      byDay.putIfAbsent(_dayKey(entry.purchasedAt), () => {}).add(k);
    }
    final pairCounts = <String, int>{};
    for (final basket in byDay.values) {
      final list = basket.toList()..sort();
      for (var i = 0; i < list.length; i++) {
        for (var j = i + 1; j < list.length; j++) {
          final pairKey = '${list[i]}|${list[j]}';
          pairCounts[pairKey] = (pairCounts[pairKey] ?? 0) + 1;
        }
      }
    }
    for (final pair in pairCounts.entries) {
      if (pair.value < 3) continue;
      final parts = pair.key.split('|');
      final a = parts[0];
      final b = parts[1];
      if (onShopping.contains(a) &&
          !onShopping.contains(b) &&
          !stockedInPantry.contains(b)) {
        add(
          SmartNotification(
            id: 'personalized:copurchase:$a:$b',
            title: ext.tr('snCopurchaseTitle'),
            message: ext.tr('snCopurchaseMsg', {
              'a': displayByKey[a],
              'b': displayByKey[b],
            }),
            createdAt: now,
            category: SmartNotificationCategory.personalized,
            priority: SmartNotificationPriority.info,
            action: SmartNotificationAction.openShopping,
            relatedItemName: displayByKey[b],
          ),
        );
      }
    }
  }

  void _evaluateBackups({
    required BackupNotificationSnapshot? snapshot,
    required NotificationPreferences preferences,
    required DateTime now,
    required ExtL10n ext,
    required String locale,
    required void Function(SmartNotification) add,
  }) {
    if (snapshot == null) return;

    if (preferences.backups) {
      final lastSuccess = snapshot.lastSuccessAt;
      final lastFailure = snapshot.lastFailureAt;
      final hasUnresolvedFailure =
          lastFailure != null &&
          (lastSuccess == null || lastFailure.isAfter(lastSuccess));

      if (hasUnresolvedFailure) {
        final reason = (snapshot.lastFailureReason ?? '').trim();
        add(
          SmartNotification(
            id: 'backup:failed:${lastFailure.toUtc().toIso8601String()}',
            title: ext.tr('snBackupFailedTitle'),
            message: reason.isEmpty
                ? ext.tr('snBackupFailedNoReasonMsg', {
                    'date': _safeFormatDateTime(lastFailure.toLocal(), locale),
                  })
                : ext.tr('snBackupFailedReasonMsg', {'reason': reason}),
            createdAt: lastFailure,
            category: SmartNotificationCategory.backups,
            priority: SmartNotificationPriority.high,
            action: SmartNotificationAction.openBackups,
          ),
        );
      } else if (lastSuccess != null) {
        final type = (snapshot.lastBackupType ?? '').trim();
        final location = (snapshot.lastBackupLocation ?? '').trim();
        final details = [
          _safeFormatDateTime(lastSuccess.toLocal(), locale),
          if (type.isNotEmpty) type,
          if (location.isNotEmpty) location,
        ].join(' · ');
        add(
          SmartNotification(
            id: 'backup:success:${lastSuccess.toUtc().toIso8601String()}',
            title: ext.tr('snBackupSuccessTitle'),
            message: ext.tr('snBackupSuccessMsg', {'details': details}),
            createdAt: lastSuccess,
            category: SmartNotificationCategory.backups,
            priority: SmartNotificationPriority.info,
            action: SmartNotificationAction.openBackups,
          ),
        );
      }

      if (snapshot.isOverdue) {
        final lastText = lastSuccess == null
            ? ext.tr('snBackupNeverMsg')
            : ext.tr('snBackupLastMsg', {
                'date': _safeFormatDateTime(lastSuccess.toLocal(), locale),
              });
        add(
          SmartNotification(
            id: 'backup:overdue:${_dayKey(now)}',
            title: ext.tr('snBackupOverdueTitle'),
            message: ext.tr('snBackupOverdueMsg', {'last': lastText}),
            createdAt: now,
            category: SmartNotificationCategory.backups,
            priority: SmartNotificationPriority.warning,
            action: SmartNotificationAction.openBackups,
          ),
        );
      }
    }

    if (preferences.important) {
      for (final event in snapshot.retentionEvents) {
        final eventDate = _safeFormatDateTime(event.deletedAt.toLocal(), locale);
        add(
          SmartNotification(
            id: 'backup:retention:${event.id}',
            title: ext.tr('snBackupRetentionTitle'),
            message: ext.tr('snBackupRetentionMsg', {
              'date': eventDate,
              'limit': event.retentionLimit,
            }),
            createdAt: event.deletedAt,
            category: SmartNotificationCategory.system,
            priority: SmartNotificationPriority.info,
            action: SmartNotificationAction.openBackups,
          ),
        );
      }
    }
  }

  static DateTime _calendarDay(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static String _dayKey(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  static String _fmtQty(double value) =>
      value == value.roundToDouble() ? value.round().toString() : value.toStringAsFixed(1);

  static String _safeFormatDate(DateTime value, String locale) {
    try {
      return DateFormat.yMMMd(locale).format(value);
    } catch (_) {
      return '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
    }
  }

  static String _safeFormatDateTime(DateTime value, String locale) {
    try {
      return DateFormat.yMMMd(locale).add_jm().format(value);
    } catch (_) {
      final hh = value.hour.toString().padLeft(2, '0');
      final mm = value.minute.toString().padLeft(2, '0');
      return '${_safeFormatDate(value, locale)} $hh:$mm';
    }
  }
}
