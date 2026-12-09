import 'package:alacena/data/notifications/notification_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('loads defaults and persists all notification preferences', () async {
    final defaults = await NotificationPreferences.load();
    expect(defaults.enabled, isTrue);
    expect(defaults.delivery, NotificationDelivery.both);
    expect(defaults.expiration, isTrue);
    expect(defaults.lowStock, isTrue);
    expect(defaults.shoppingReminder, isTrue);
    expect(defaults.appUpdates, isTrue);
    expect(defaults.important, isTrue);

    await defaults
        .copyWith(
          enabled: false,
          delivery: NotificationDelivery.internal,
          expiration: false,
          lowStock: false,
          shoppingReminder: false,
          appUpdates: false,
          important: false,
        )
        .save();

    final restored = await NotificationPreferences.load();
    expect(restored.enabled, isFalse);
    expect(restored.delivery, NotificationDelivery.internal);
    expect(restored.showsSystem, isFalse);
    expect(restored.showsInternally, isFalse);
    expect(restored.expiration, isFalse);
    expect(restored.lowStock, isFalse);
    expect(restored.shoppingReminder, isFalse);
    expect(restored.appUpdates, isFalse);
    expect(restored.important, isFalse);
  });

  test('delivery mode determines enabled channels', () {
    const settings = NotificationPreferences();
    expect(settings.showsSystem, isTrue);
    expect(settings.showsInternally, isTrue);
    expect(
      settings.copyWith(delivery: NotificationDelivery.system).showsSystem,
      isTrue,
    );
    expect(
      settings.copyWith(delivery: NotificationDelivery.system).showsInternally,
      isFalse,
    );
    expect(
      settings.copyWith(delivery: NotificationDelivery.internal).showsSystem,
      isFalse,
    );
    expect(
      settings
          .copyWith(delivery: NotificationDelivery.internal)
          .showsInternally,
      isTrue,
    );
  });
}
