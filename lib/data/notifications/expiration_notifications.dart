import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/models.dart';
import '../../domain/services/smart_notification_engine.dart';
import '../../l10n/ext_localizations.dart';
import 'notification_preferences.dart';

/// Current Android notification permission and OS channel status.
class AndroidNotificationStatus {
  const AndroidNotificationStatus({
    required this.supported,
    required this.runtimeGranted,
    required this.systemEnabled,
    required this.permanentlyDenied,
  });

  final bool supported;
  final bool runtimeGranted;
  final bool systemEnabled;
  final bool permanentlyDenied;

  bool get canShowSystemNotifications =>
      !supported || (runtimeGranted && systemEnabled);
}

/// Callback invoked when a user taps a native notification payload.
typedef NotificationTapHandler = void Function(String? payload);

/// Optional override hook used in automated tests to inspect real payloads.
typedef OutOfStockNativeDispatchHook = Future<bool> Function({
  required int id,
  required String channelId,
  required String channelName,
  required String channelDescription,
  required String title,
  required String body,
  required String payload,
});

/// Reliable local notification service for Alacena:
/// - Schedules expiration milestones (5, 4, 3, 2, 1, 0 days before and
///   5, 10, 30 days after expiration).
/// - Dispatches immediate native Android alerts for out-of-stock products.
/// - Manages Android notification channels, runtime permissions, and tap
///   routing without external servers or push credentials.
class ExpirationNotifications {
  ExpirationNotifications._();
  static final instance = ExpirationNotifications._();

  static const String expirationChannelId = 'expiration_reminders';
  static const String stockAlertsChannelId = 'stock_alerts';

  final _plugin = FlutterLocalNotificationsPlugin();
  Future<bool>? _initialization;
  NotificationTapHandler? _tapHandler;
  String? _pendingLaunchPayload;
  OutOfStockNativeDispatchHook? _testOutOfStockHook;
  AndroidNotificationStatus? _testPermissionStatusOverride;

  /// Installs or clears a test hook for out-of-stock native notifications.
  @visibleForTesting
  void setTestOverrides({
    OutOfStockNativeDispatchHook? outOfStockHook,
    AndroidNotificationStatus? permissionStatus,
  }) {
    _testOutOfStockHook = outOfStockHook;
    _testPermissionStatusOverride = permissionStatus;
  }

  /// Registers or updates the handler called when the user taps an Android
  /// notification, and immediately forwards any cold-start launch payload.
  void setTapHandler(NotificationTapHandler handler) {
    _tapHandler = handler;
    final pending = _pendingLaunchPayload;
    if (pending != null) {
      _pendingLaunchPayload = null;
      handler(pending);
    }
  }

  /// Initializes the local notification plugin and ensures Android channels
  /// exist. Safe to call repeatedly across startup, settings, and saves.
  Future<bool> initialize({
    NotificationTapHandler? onNotificationTap,
    String expirationChannelName = 'Vencimientos',
    String expirationChannelDescription =
        'Avisos locales sobre fechas de vencimiento.',
    String stockChannelName = 'Alertas de inventario',
    String stockChannelDescription =
        'Avisos locales cuando un producto se marca como agotado.',
  }) async {
    if (onNotificationTap != null) {
      setTapHandler(onNotificationTap);
    }
    return _initialize(
      expirationChannelName: expirationChannelName,
      expirationChannelDescription: expirationChannelDescription,
      stockChannelName: stockChannelName,
      stockChannelDescription: stockChannelDescription,
    );
  }

  Future<bool> _initialize({
    String expirationChannelName = 'Vencimientos',
    String expirationChannelDescription =
        'Avisos locales sobre fechas de vencimiento.',
    String stockChannelName = 'Alertas de inventario',
    String stockChannelDescription =
        'Avisos locales cuando un producto se marca como agotado.',
  }) async {
    try {
      final pending = _initialization ??= _initializePlugin(
        expirationChannelName: expirationChannelName,
        expirationChannelDescription: expirationChannelDescription,
        stockChannelName: stockChannelName,
        stockChannelDescription: stockChannelDescription,
      );
      return await pending;
    } on MissingPluginException {
      _initialization = null;
      return false;
    } catch (_) {
      _initialization = null;
      return false;
    }
  }

  Future<bool> _initializePlugin({
    required String expirationChannelName,
    required String expirationChannelDescription,
    required String stockChannelName,
    required String stockChannelDescription,
  }) async {
    tz_data.initializeTimeZones();
    try {
      final timeZone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZone.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_alacena'),
      ),
      onDidReceiveNotificationResponse: (details) {
        final payload = details.payload;
        if (payload == null) return;
        final handler = _tapHandler;
        if (handler != null) {
          handler(payload);
        } else {
          _pendingLaunchPayload = payload;
        }
      },
    );

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true) {
      final payload = launchDetails?.notificationResponse?.payload;
      if (payload != null) {
        final handler = _tapHandler;
        if (handler != null) {
          handler(payload);
        } else {
          _pendingLaunchPayload = payload;
        }
      }
    }

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      await android.createNotificationChannel(
        AndroidNotificationChannel(
          expirationChannelId,
          expirationChannelName,
          description: expirationChannelDescription,
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
      );
      await android.createNotificationChannel(
        AndroidNotificationChannel(
          stockAlertsChannelId,
          stockChannelName,
          description: stockChannelDescription,
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
      );
    }
    return true;
  }

  /// Generates a stable positive 31-bit notification ID for a given
  /// `(itemId, offsetDays)` pair without assuming UUID hex length.
  static int notificationIdFor(String itemId, int offsetDays) {
    var hash = 2166136261;
    final input = '$itemId:$offsetDays';
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 16777619) & 0x7FFFFFFF;
    }
    return hash;
  }

  /// Reads the real Android runtime permission (`POST_NOTIFICATIONS`) and
  /// OS-level enabled toggle cleanly without triggering prompts.
  Future<AndroidNotificationStatus> getAndroidPermissionStatus() async {
    final override = _testPermissionStatusOverride;
    if (override != null) return override;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const AndroidNotificationStatus(
        supported: false,
        runtimeGranted: true,
        systemEnabled: true,
        permanentlyDenied: false,
      );
    }
    var runtimeGranted = true;
    var permanentlyDenied = false;
    var systemEnabled = true;
    try {
      final status = await Permission.notification.status;
      runtimeGranted = status.isGranted || status.isLimited || status.isProvisional;
      permanentlyDenied = status.isPermanentlyDenied;
    } catch (_) {}
    try {
      final initialized = await _initialize();
      if (initialized) {
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final enabled = await android?.areNotificationsEnabled();
        if (enabled != null) {
          systemEnabled = enabled;
        }
      }
    } catch (_) {}
    return AndroidNotificationStatus(
      supported: true,
      runtimeGranted: runtimeGranted,
      systemEnabled: systemEnabled,
      permanentlyDenied: permanentlyDenied,
    );
  }

  /// Requests Android `POST_NOTIFICATIONS` permission when invoked by an
  /// explicit user action (such as enabling system alerts or tapping Allow).
  Future<bool> requestAndroidPermission() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }
    final initialized = await _initialize();
    if (!initialized) return false;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final granted = await android?.requestNotificationsPermission();
      return granted ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Dispatches an immediate native Android notification when a pantry product
  /// transitions to out-of-stock (`quantity == 0`).
  Future<bool> showOutOfStockNotification({
    required String itemId,
    required String itemName,
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
    bool checkPermission = false,
  }) async {
    final preferences = await NotificationPreferences.load();
    if (!preferences.showsSystem || !preferences.lowStock) return false;

    final id = notificationIdFor('out_of_stock:$itemId', 0);
    final payload = 'pantry:${Uri.encodeComponent(itemId)}';

    final hook = _testOutOfStockHook;
    if (hook != null) {
      final status = await getAndroidPermissionStatus();
      if (!status.canShowSystemNotifications) return false;
      return hook(
        id: id,
        channelId: stockAlertsChannelId,
        channelName: channelName,
        channelDescription: channelDescription,
        title: title,
        body: body,
        payload: payload,
      );
    }

    final initialized = await _initialize(
      stockChannelName: channelName,
      stockChannelDescription: channelDescription,
    );
    if (!initialized) return false;

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      if (checkPermission) {
        final granted = await android.requestNotificationsPermission();
        if (granted == false) return false;
      }
      final osEnabled = await android.areNotificationsEnabled();
      if (osEnabled == false) return false;
    }

    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          stockAlertsChannelId,
          channelName,
          channelDescription: channelDescription,
          icon: 'ic_stat_alacena',
          importance: Importance.high,
          priority: Priority.high,
          visibility: NotificationVisibility.public,
          playSound: true,
          enableVibration: true,
          ticker: title,
        ),
      ),
      payload: payload,
    );
    return true;
  }

  /// Schedules all upcoming expiration milestones (5, 4, 3, 2, 1, 0 days before
  /// and 5, 10, 30 days after [expiresAt]) for a single pantry batch [itemId].
  /// Cancels any previous schedule for [itemId] first to prevent duplicates.
  Future<bool> schedule(
    String itemId,
    DateTime expiresAt, {
    required String title,
    required String body,
    required String channelName,
    required String channelDescription,
    String? itemName,
    String? locale,
    bool isSpanish = true,
    bool checkPermission = true,
  }) async {
    final effectiveLocale = locale ?? (isSpanish ? 'es' : 'en');
    final preferences = await NotificationPreferences.load();
    if (!preferences.showsSystem || !preferences.expiration) return false;
    final initialized = await _initialize(
      expirationChannelName: channelName,
      expirationChannelDescription: channelDescription,
    );
    if (!initialized) return false;
    if (checkPermission) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final permissionGranted =
          await android?.requestNotificationsPermission();
      if (permissionGranted == false) return false;
    }

    await cancel(itemId);

    final now = tz.TZDateTime.now(tz.local);
    var scheduledAny = false;
    final label = (itemName ?? '').trim();

    for (final offsetDays in SmartNotificationEngine.allExpirationMilestones) {
      final targetDate = DateTime(
        expiresAt.year,
        expiresAt.month,
        expiresAt.day,
      ).subtract(Duration(days: offsetDays));
      final scheduled = tz.TZDateTime(
        tz.local,
        targetDate.year,
        targetDate.month,
        targetDate.day,
        9,
      );
      if (!scheduled.isAfter(now)) continue;

      final milestoneBody = label.isEmpty
          ? body
          : _milestoneBody(label, offsetDays, locale: effectiveLocale);
      final numericId = notificationIdFor(itemId, offsetDays);
      final isHigh = offsetDays <= 1;

      await _plugin.zonedSchedule(
        id: numericId,
        title: title,
        body: milestoneBody,
        scheduledDate: scheduled,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            expirationChannelId,
            channelName,
            channelDescription: channelDescription,
            icon: 'ic_stat_alacena',
            importance: isHigh ? Importance.high : Importance.defaultImportance,
            priority: isHigh ? Priority.high : Priority.defaultPriority,
            visibility: NotificationVisibility.public,
            playSound: true,
            enableVibration: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
      scheduledAny = true;
    }
    return scheduledAny;
  }

  /// Cancels every scheduled expiration milestone for [itemId].
  Future<void> cancel(String itemId) async {
    final initialized = await _initialize();
    if (!initialized) return;
    for (final offsetDays in SmartNotificationEngine.allExpirationMilestones) {
      await _plugin.cancel(id: notificationIdFor(itemId, offsetDays));
    }
  }

  /// Synchronizes OS-level scheduled notifications for all pantry items against
  /// [preferences], checking permission only once before scheduling.
  Future<void> syncAll(
    List<PantryItem> items, {
    required NotificationPreferences preferences,
    required String title,
    required String Function(String itemName) bodyBuilder,
    required String channelName,
    required String channelDescription,
    required String locale,
  }) async {
    final initialized = await _initialize(
      expirationChannelName: channelName,
      expirationChannelDescription: channelDescription,
    );
    if (!initialized) return;
    final shouldSchedule = preferences.showsSystem && preferences.expiration;
    if (shouldSchedule) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final granted = await android?.requestNotificationsPermission();
      if (granted == false) return;
    }
    for (final item in items) {
      final expirationDate = item.expiresAt;
      if (shouldSchedule && expirationDate != null) {
        await schedule(
          item.id,
          expirationDate,
          title: title,
          body: bodyBuilder(item.name),
          channelName: channelName,
          channelDescription: channelDescription,
          itemName: item.name,
          locale: locale,
          checkPermission: false,
        );
      } else {
        await cancel(item.id);
      }
    }
  }

  static String _milestoneBody(
    String itemName,
    int offsetDays, {
    String? locale,
    bool isSpanish = true,
  }) {
    final ext = ExtL10n.of(locale ?? (isSpanish ? 'es' : 'en'));
    if (offsetDays > 1) {
      return ext.tr('expMilestoneMulti', {'item': itemName, 'days': offsetDays});
    }
    if (offsetDays == 1) {
      return ext.tr('expMilestoneTomorrow', {'item': itemName});
    }
    if (offsetDays == 0) {
      return ext.tr('expMilestoneToday', {'item': itemName});
    }
    final overdue = -offsetDays;
    return ext.tr('expMilestoneOverdue', {'item': itemName, 'days': overdue});
  }
}
