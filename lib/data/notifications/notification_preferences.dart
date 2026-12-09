import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

enum NotificationDelivery { system, internal, both }

enum NotificationType {
  expiration,
  lowStock,
  shoppingReminder,
  appUpdates,
  important,
  habits,
  backups,
}

class NotificationPreferences {
  const NotificationPreferences({
    this.enabled = true,
    this.delivery = NotificationDelivery.both,
    this.expiration = true,
    this.lowStock = true,
    this.shoppingReminder = true,
    this.appUpdates = true,
    this.important = true,
    this.habits = true,
    this.backups = true,
    this.reminderFrequencyDays = 3,
    this.customLowStockThresholds = const {},
  });

  static const _enabledKey = 'notifications_enabled';
  static const _deliveryKey = 'notifications_delivery';
  static const _frequencyKey = 'notifications_reminder_frequency_days';
  static const _thresholdsKey = 'notifications_custom_stock_thresholds';
  static const _typeKeys = <NotificationType, String>{
    NotificationType.expiration: 'notifications_expiration',
    NotificationType.lowStock: 'notifications_low_stock',
    NotificationType.shoppingReminder: 'notifications_shopping_reminder',
    NotificationType.appUpdates: 'notifications_app_updates',
    NotificationType.important: 'notifications_important',
    NotificationType.habits: 'notifications_habits',
    NotificationType.backups: 'notifications_backups',
  };

  final bool enabled;
  final NotificationDelivery delivery;
  final bool expiration;
  final bool lowStock;
  final bool shoppingReminder;
  final bool appUpdates;
  final bool important;
  final bool habits;
  final bool backups;

  /// Controls how many days must pass before repeating list/out-of-stock
  /// reminders (1–14 days, default 3).
  final int reminderFrequencyDays;

  /// Optional per-product minimum stock threshold keyed by normalized name.
  final Map<String, double> customLowStockThresholds;

  bool get showsSystem =>
      enabled &&
      (delivery == NotificationDelivery.system ||
          delivery == NotificationDelivery.both);

  bool get showsInternally =>
      enabled &&
      (delivery == NotificationDelivery.internal ||
          delivery == NotificationDelivery.both);

  bool isEnabled(NotificationType type) => switch (type) {
    NotificationType.expiration => expiration,
    NotificationType.lowStock => lowStock,
    NotificationType.shoppingReminder => shoppingReminder,
    NotificationType.appUpdates => appUpdates,
    NotificationType.important => important,
    NotificationType.habits => habits,
    NotificationType.backups => backups,
  };

  NotificationPreferences copyWith({
    bool? enabled,
    NotificationDelivery? delivery,
    bool? expiration,
    bool? lowStock,
    bool? shoppingReminder,
    bool? appUpdates,
    bool? important,
    bool? habits,
    bool? backups,
    int? reminderFrequencyDays,
    Map<String, double>? customLowStockThresholds,
  }) => NotificationPreferences(
    enabled: enabled ?? this.enabled,
    delivery: delivery ?? this.delivery,
    expiration: expiration ?? this.expiration,
    lowStock: lowStock ?? this.lowStock,
    shoppingReminder: shoppingReminder ?? this.shoppingReminder,
    appUpdates: appUpdates ?? this.appUpdates,
    important: important ?? this.important,
    habits: habits ?? this.habits,
    backups: backups ?? this.backups,
    reminderFrequencyDays:
        (reminderFrequencyDays ?? this.reminderFrequencyDays).clamp(1, 14),
    customLowStockThresholds:
        customLowStockThresholds ?? this.customLowStockThresholds,
  );

  static Future<NotificationPreferences> load() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final deliveryName = preferences.getString(_deliveryKey);
      final delivery = NotificationDelivery.values.firstWhere(
        (value) => value.name == deliveryName,
        orElse: () => NotificationDelivery.both,
      );
      final thresholds = <String, double>{};
      final rawThresholds = preferences.getString(_thresholdsKey);
      if (rawThresholds != null && rawThresholds.trim().isNotEmpty) {
        try {
          final decoded = jsonDecode(rawThresholds) as Map<String, Object?>;
          for (final entry in decoded.entries) {
            final val = (entry.value as num?)?.toDouble();
            if (val != null && val > 0) {
              thresholds[entry.key] = val;
            }
          }
        } catch (_) {}
      }
      return NotificationPreferences(
        enabled: preferences.getBool(_enabledKey) ?? true,
        delivery: delivery,
        expiration:
            preferences.getBool(_typeKeys[NotificationType.expiration]!) ??
            true,
        lowStock:
            preferences.getBool(_typeKeys[NotificationType.lowStock]!) ?? true,
        shoppingReminder:
            preferences.getBool(
              _typeKeys[NotificationType.shoppingReminder]!,
            ) ??
            true,
        appUpdates:
            preferences.getBool(_typeKeys[NotificationType.appUpdates]!) ??
            true,
        important:
            preferences.getBool(_typeKeys[NotificationType.important]!) ?? true,
        habits:
            preferences.getBool(_typeKeys[NotificationType.habits]!) ?? true,
        backups:
            preferences.getBool(_typeKeys[NotificationType.backups]!) ?? true,
        reminderFrequencyDays:
            (preferences.getInt(_frequencyKey) ?? 3).clamp(1, 14),
        customLowStockThresholds: thresholds,
      );
    } catch (_) {
      return const NotificationPreferences();
    }
  }

  Future<void> save() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_enabledKey, enabled);
    await preferences.setString(_deliveryKey, delivery.name);
    await preferences.setBool(
      _typeKeys[NotificationType.expiration]!,
      expiration,
    );
    await preferences.setBool(_typeKeys[NotificationType.lowStock]!, lowStock);
    await preferences.setBool(
      _typeKeys[NotificationType.shoppingReminder]!,
      shoppingReminder,
    );
    await preferences.setBool(
      _typeKeys[NotificationType.appUpdates]!,
      appUpdates,
    );
    await preferences.setBool(
      _typeKeys[NotificationType.important]!,
      important,
    );
    await preferences.setBool(_typeKeys[NotificationType.habits]!, habits);
    await preferences.setBool(_typeKeys[NotificationType.backups]!, backups);
    await preferences.setInt(_frequencyKey, reminderFrequencyDays.clamp(1, 14));
    await preferences.setString(
      _thresholdsKey,
      jsonEncode(customLowStockThresholds),
    );
  }
}
