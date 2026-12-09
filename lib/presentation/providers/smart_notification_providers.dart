import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/backup/backup_schedule.dart';
import '../../data/backup/backup_scheduler.dart';
import '../../data/notifications/notification_preferences.dart';
import '../../domain/models.dart';
import '../../domain/models/smart_notification.dart';
import '../../domain/services/smart_notification_engine.dart';
import 'app_providers.dart';

const String _kReadNotificationIdsKey = 'smart_notifications_read_ids_v1';
const String _kDismissedNotificationIdsKey =
    'smart_notifications_dismissed_ids_v1';
const String _kOutOfStockEventsKey = 'smart_out_of_stock_events_v1';
const String _kManualBackupSuccessAtKey = 'smart_backup_last_success_at_v1';
const String _kManualBackupTypeKey = 'smart_backup_last_type_v1';
const String _kManualBackupLocationKey = 'smart_backup_last_location_v1';
const String _kManualBackupFailureAtKey = 'smart_backup_last_failure_at_v1';
const String _kManualBackupFailureReasonKey =
    'smart_backup_last_failure_reason_v1';

final smartNotificationEngineProvider = Provider<SmartNotificationEngine>(
  (_) => const SmartNotificationEngine(),
);

/// Persisted read/dismissed state and out-of-stock events for the unified center.
class NotificationInboxState {
  const NotificationInboxState({
    this.readIds = const {},
    this.dismissedIds = const {},
    this.outOfStockEvents = const [],
  });

  final Set<String> readIds;
  final Set<String> dismissedIds;
  final List<OutOfStockNotificationEvent> outOfStockEvents;
}

class NotificationInboxNotifier extends Notifier<NotificationInboxState> {
  Future<void>? _loadFuture;

  @override
  NotificationInboxState build() {
    _loadFuture = _load();
    return const NotificationInboxState();
  }

  Future<void> ensureLoaded() async {
    await (_loadFuture ??= _load());
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final read =
          (prefs.getStringList(_kReadNotificationIdsKey) ?? const []).toSet();
      final dismissed =
          (prefs.getStringList(_kDismissedNotificationIdsKey) ?? const [])
              .toSet();
      final events = <OutOfStockNotificationEvent>[];
      final rawEvents = prefs.getString(_kOutOfStockEventsKey);
      if (rawEvents != null && rawEvents.trim().isNotEmpty) {
        final decoded = jsonDecode(rawEvents);
        if (decoded is List) {
          for (final entry in decoded.whereType<Map<String, Object?>>()) {
            try {
              events.add(OutOfStockNotificationEvent.fromJson(entry));
            } catch (_) {}
          }
        }
      }
      state = NotificationInboxState(
        readIds: read,
        dismissedIds: dismissed,
        outOfStockEvents: events,
      );
    } catch (_) {}
  }

  Future<void> markRead(String id) async {
    await ensureLoaded();
    if (state.readIds.contains(id)) return;
    final next = {...state.readIds, id};
    state = NotificationInboxState(
      readIds: next,
      dismissedIds: state.dismissedIds,
      outOfStockEvents: state.outOfStockEvents,
    );
    await _persist();
  }

  Future<void> markAllRead(Iterable<String> ids) async {
    await ensureLoaded();
    final next = {...state.readIds, ...ids};
    state = NotificationInboxState(
      readIds: next,
      dismissedIds: state.dismissedIds,
      outOfStockEvents: state.outOfStockEvents,
    );
    await _persist();
  }

  Future<void> dismiss(String id) async {
    await ensureLoaded();
    final nextDismissed = {...state.dismissedIds, id};
    final nextEvents = state.outOfStockEvents
        .where((e) => e.id != id || e.isActiveCycle)
        .toList();
    state = NotificationInboxState(
      readIds: state.readIds,
      dismissedIds: nextDismissed,
      outOfStockEvents: nextEvents,
    );
    await _persist();
  }

  Future<void> dismissAll(Iterable<String> ids) async {
    await ensureLoaded();
    final idSet = ids.toSet();
    final nextDismissed = {...state.dismissedIds, ...idSet};
    final nextEvents = state.outOfStockEvents
        .where((e) => !idSet.contains(e.id) || e.isActiveCycle)
        .toList();
    state = NotificationInboxState(
      readIds: state.readIds,
      dismissedIds: nextDismissed,
      outOfStockEvents: nextEvents,
    );
    await _persist();
  }

  /// Records an out-of-stock transition once per depletion cycle.
  /// Returns the created event, or `null` when [itemId] is already out-of-stock.
  Future<OutOfStockNotificationEvent?> recordOutOfStock({
    required String itemId,
    required String itemName,
    DateTime? at,
  }) async {
    await ensureLoaded();
    final alreadyActive = state.outOfStockEvents.any(
      (e) => e.itemId == itemId && e.isActiveCycle,
    );
    if (alreadyActive) return null;
    final createdAt = at ?? DateTime.now();
    final event = OutOfStockNotificationEvent(
      id: 'out:$itemId:${createdAt.microsecondsSinceEpoch}',
      itemId: itemId,
      itemName: itemName,
      createdAt: createdAt,
      isActiveCycle: true,
    );
    final updated = [event, ...state.outOfStockEvents];
    final bounded = updated.length > 200 ? updated.sublist(0, 200) : updated;
    state = NotificationInboxState(
      readIds: state.readIds,
      dismissedIds: state.dismissedIds,
      outOfStockEvents: bounded,
    );
    await _persist();
    return event;
  }

  /// Clears active out-of-stock cycle markers for [itemId] after restock/delete
  /// so a future depletion generates a fresh notification cleanly.
  Future<void> markRestocked(String itemId) async {
    await ensureLoaded();
    var changed = false;
    final nextEvents = [
      for (final e in state.outOfStockEvents)
        if (e.itemId == itemId && e.isActiveCycle) ...[
          (() {
            changed = true;
            return e.copyWith(isActiveCycle: false);
          })(),
        ] else
          e,
    ];
    if (!changed) return;
    state = NotificationInboxState(
      readIds: state.readIds,
      dismissedIds: state.dismissedIds,
      outOfStockEvents: nextEvents,
    );
    await _persist();
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Keep lists bounded to avoid unbounded preference growth.
      final readList = state.readIds.toList();
      final dismissedList = state.dismissedIds.toList();
      await prefs.setStringList(
        _kReadNotificationIdsKey,
        readList.length > 500
            ? readList.sublist(readList.length - 500)
            : readList,
      );
      await prefs.setStringList(
        _kDismissedNotificationIdsKey,
        dismissedList.length > 500
            ? dismissedList.sublist(dismissedList.length - 500)
            : dismissedList,
      );
      await prefs.setString(
        _kOutOfStockEventsKey,
        jsonEncode(state.outOfStockEvents.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }
}

final notificationInboxProvider =
    NotifierProvider<NotificationInboxNotifier, NotificationInboxState>(
      NotificationInboxNotifier.new,
    );

/// Records verified backup execution results (manual or automatic) so the
/// notification engine only reports real outcomes.
class BackupStatusRecorder {
  BackupStatusRecorder._();

  static Future<void> recordSuccess({
    required String type,
    String? location,
    DateTime? at,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kManualBackupSuccessAtKey,
        (at ?? DateTime.now()).toUtc().toIso8601String(),
      );
      await prefs.setString(_kManualBackupTypeKey, type);
      if (location != null && location.trim().isNotEmpty) {
        await prefs.setString(_kManualBackupLocationKey, location.trim());
      } else {
        await prefs.remove(_kManualBackupLocationKey);
      }
      await prefs.remove(_kManualBackupFailureAtKey);
      await prefs.remove(_kManualBackupFailureReasonKey);
    } catch (_) {}
  }

  static Future<void> recordFailure(String reason, {DateTime? at}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kManualBackupFailureAtKey,
        (at ?? DateTime.now()).toUtc().toIso8601String(),
      );
      await prefs.setString(_kManualBackupFailureReasonKey, reason.trim());
    } catch (_) {}
  }
}

/// Loads real backup status combining scheduled backup metadata, manual
/// backup outcomes, and retention events.
final backupNotificationSnapshotProvider =
    FutureProvider<BackupNotificationSnapshot>((ref) async {
      final retentionEvents =
          await ref.watch(backupRetentionEventsProvider.future);
      DateTime? lastSuccess;
      DateTime? lastFailure;
      String? failureReason;
      String? backupType;
      String? backupLocation;
      var isOverdue = false;

      try {
        final prefs = await SharedPreferences.getInstance();
        final manualSuccessRaw = prefs.getString(_kManualBackupSuccessAtKey);
        final manualSuccess = manualSuccessRaw == null
            ? null
            : DateTime.tryParse(manualSuccessRaw);
        final manualFailureRaw = prefs.getString(_kManualBackupFailureAtKey);
        final manualFailure = manualFailureRaw == null
            ? null
            : DateTime.tryParse(manualFailureRaw);
        final manualFailureReason =
            prefs.getString(_kManualBackupFailureReasonKey);
        backupType = prefs.getString(_kManualBackupTypeKey);
        backupLocation = prefs.getString(_kManualBackupLocationKey);

        final autoSuccessRaw = prefs.getString(automaticBackupLastSuccessKey);
        final autoSuccess = autoSuccessRaw == null
            ? null
            : DateTime.tryParse(autoSuccessRaw);
        final autoError = prefs.getString(automaticBackupLastErrorKey);
        final frequency = backupFrequencyFromName(
          prefs.getString(automaticBackupFrequencyKey),
        );
        final customDays = prefs.getInt(automaticBackupCustomDaysKey) ?? 15;

        if (autoSuccess != null &&
            (manualSuccess == null || autoSuccess.isAfter(manualSuccess))) {
          lastSuccess = autoSuccess;
          backupType = 'Automático';
        } else {
          lastSuccess = manualSuccess;
        }

        if (autoError != null && autoError.trim().isNotEmpty) {
          lastFailure = DateTime.now();
          failureReason = autoError;
        } else if (manualFailure != null &&
            (lastSuccess == null || manualFailure.isAfter(lastSuccess))) {
          lastFailure = manualFailure;
          failureReason = manualFailureReason;
        }

        if (frequency != BackupFrequency.never) {
          isOverdue = const BackupSchedule().isDue(
            frequency: frequency,
            lastSuccessfulBackup: lastSuccess,
            now: DateTime.now(),
            customDays: customDays,
          );
        }
      } catch (_) {}

      return BackupNotificationSnapshot(
        lastSuccessAt: lastSuccess,
        lastFailureAt: lastFailure,
        lastFailureReason: failureReason,
        lastBackupType: backupType,
        lastBackupLocation: backupLocation,
        isOverdue: isOverdue,
        retentionEvents: retentionEvents,
      );
    });

/// Live list of evaluated, deduplicated smart notifications for a specific locale.
final smartNotificationsForLocaleProvider =
    Provider.family<List<SmartNotification>, String>((ref, locale) {
      final prefsAsync = ref.watch(notificationPreferencesProvider);
      final prefs = prefsAsync.asData?.value ?? const NotificationPreferences();
      if (!prefs.showsInternally) return const [];

      final pantry =
          ref.watch(pantryItemsProvider).asData?.value ?? const <PantryItem>[];
      final shopping =
          ref.watch(shoppingItemsProvider).asData?.value ??
          const <ShoppingItem>[];
      final history =
          ref.watch(purchaseHistoryProvider).asData?.value ??
          const <PurchaseHistoryEntry>[];
      final backupSnapshot =
          ref.watch(backupNotificationSnapshotProvider).asData?.value;
      final inbox = ref.watch(notificationInboxProvider);

      return ref
          .read(smartNotificationEngineProvider)
          .evaluate(
            pantryItems: pantry,
            shoppingItems: shopping,
            purchaseHistory: history,
            preferences: prefs,
            backupSnapshot: backupSnapshot,
            outOfStockEvents: inbox.outOfStockEvents,
            locale: locale,
            readIds: inbox.readIds,
            dismissedIds: inbox.dismissedIds,
          );
    });

/// Live list of evaluated, deduplicated smart notifications for the active app locale.
final smartNotificationsProvider = Provider<List<SmartNotification>>((ref) {
  final locale = ref.watch(preferencesProvider).locale.toString();
  return ref.watch(smartNotificationsForLocaleProvider(locale));
});

/// Unused import guard for dart:convert if needed later.
String encodeNotificationSnapshotSummary(List<SmartNotification> items) =>
    jsonEncode(items.map((e) => e.id).toList());
