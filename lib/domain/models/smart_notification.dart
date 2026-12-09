import '../models.dart';

/// Unified categories for the Smart Notification Center.
enum SmartNotificationCategory {
  expiration,
  outOfStock,
  lowStock,
  shoppingList,
  habits,
  personalized,
  backups,
  system,
}

/// Visual and behavioral priority levels for notifications.
enum SmartNotificationPriority { info, warning, high }

/// Navigation target associated with a notification.
enum SmartNotificationAction {
  openPantry,
  openShopping,
  openBackups,
  openDishes,
}

/// A single verifiable, deduplicated notification item.
class SmartNotification {
  const SmartNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.category,
    required this.priority,
    this.isRead = false,
    this.action,
    this.relatedItemId,
    this.relatedItemName,
  });

  /// Deterministic event key used to prevent duplicate notifications.
  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final SmartNotificationCategory category;
  final SmartNotificationPriority priority;
  final bool isRead;
  final SmartNotificationAction? action;
  final String? relatedItemId;
  final String? relatedItemName;

  SmartNotification copyWith({bool? isRead}) => SmartNotification(
    id: id,
    title: title,
    message: message,
    createdAt: createdAt,
    category: category,
    priority: priority,
    isRead: isRead ?? this.isRead,
    action: action,
    relatedItemId: relatedItemId,
    relatedItemName: relatedItemName,
  );
}

/// Snapshot of real backup execution state used to generate verified backup
/// notifications (success, failure, overdue, retention).
class BackupNotificationSnapshot {
  const BackupNotificationSnapshot({
    this.lastSuccessAt,
    this.lastFailureAt,
    this.lastFailureReason,
    this.lastBackupType,
    this.lastBackupLocation,
    this.isOverdue = false,
    this.retentionEvents = const [],
  });

  final DateTime? lastSuccessAt;
  final DateTime? lastFailureAt;
  final String? lastFailureReason;
  final String? lastBackupType;
  final String? lastBackupLocation;
  final bool isOverdue;
  final List<BackupRetentionEvent> retentionEvents;
}

/// Persisted notification event recorded after a confirmed transition of a
/// pantry item to out-of-stock (`quantity == 0`).
class OutOfStockNotificationEvent {
  const OutOfStockNotificationEvent({
    required this.id,
    required this.itemId,
    required this.itemName,
    required this.createdAt,
    this.isActiveCycle = true,
  });

  final String id;
  final String itemId;
  final String itemName;
  final DateTime createdAt;

  /// True while the item remains out of stock for this depletion cycle;
  /// reset to false when restocked so future depletions create new events.
  final bool isActiveCycle;

  OutOfStockNotificationEvent copyWith({
    String? itemName,
    bool? isActiveCycle,
  }) => OutOfStockNotificationEvent(
    id: id,
    itemId: itemId,
    itemName: itemName ?? this.itemName,
    createdAt: createdAt,
    isActiveCycle: isActiveCycle ?? this.isActiveCycle,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'itemId': itemId,
    'itemName': itemName,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'isActiveCycle': isActiveCycle,
  };

  factory OutOfStockNotificationEvent.fromJson(Map<String, Object?> json) =>
      OutOfStockNotificationEvent(
        id: json['id']! as String,
        itemId: json['itemId']! as String,
        itemName: json['itemName']! as String,
        createdAt:
            DateTime.tryParse(json['createdAt'] as String? ?? '')?.toLocal() ??
            DateTime.now(),
        isActiveCycle: json['isActiveCycle'] as bool? ?? true,
      );
}
