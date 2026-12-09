import 'package:alacena/data/backup/backup_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const schedule = BackupSchedule();
  final now = DateTime(2026, 11, 30, 12);

  test('calculates every fixed interval and never', () {
    final last = DateTime(2026, 11, 1, 12);
    final expected = {
      BackupFrequency.never: null,
      BackupFrequency.daily: DateTime(2026, 11, 2, 12),
      BackupFrequency.everyFiveDays: DateTime(2026, 11, 6, 12),
      BackupFrequency.weekly: DateTime(2026, 11, 8, 12),
      BackupFrequency.everyTenDays: DateTime(2026, 11, 11, 12),
      BackupFrequency.everyFifteenDays: DateTime(2026, 11, 16, 12),
      BackupFrequency.monthly: DateTime(2026, 12, 1, 12),
      BackupFrequency.everyThreeMonths: DateTime(2027, 2, 1, 12),
    };
    for (final entry in expected.entries) {
      expect(
        schedule.nextBackup(
          frequency: entry.key,
          lastSuccessfulBackup: last,
          now: now,
        ),
        entry.value,
      );
    }
  });

  test('calendar months clamp to the final day and preserve local time', () {
    expect(
      schedule.nextBackup(
        frequency: BackupFrequency.monthly,
        lastSuccessfulBackup: DateTime(2026, 1, 31, 9, 15),
        now: now,
      ),
      DateTime(2026, 2, 28, 9, 15),
    );
    expect(
      schedule.nextBackup(
        frequency: BackupFrequency.monthly,
        lastSuccessfulBackup: DateTime(2028, 1, 31, 9),
        now: now,
      ),
      DateTime(2028, 2, 29, 9),
    );
  });

  test(
    'calendar-month dates preserve UTC timestamps from saved preferences',
    () {
      final last = DateTime.utc(2026, 1, 31, 9, 15);
      final next = schedule.nextBackup(
        frequency: BackupFrequency.monthly,
        lastSuccessfulBackup: last,
        now: now,
      );

      expect(next, DateTime.utc(2026, 2, 28, 9, 15));
      expect(next!.isUtc, isTrue);
    },
  );

  test('first backup is due now and custom days are bounded', () {
    expect(
      schedule.nextBackup(
        frequency: BackupFrequency.weekly,
        lastSuccessfulBackup: null,
        now: now,
      ),
      now,
    );
    expect(
      schedule.nextBackup(
        frequency: BackupFrequency.custom,
        lastSuccessfulBackup: now,
        now: now,
        customDays: 0,
      ),
      now.add(const Duration(days: 1)),
    );
    expect(
      schedule.nextBackup(
        frequency: BackupFrequency.custom,
        lastSuccessfulBackup: now,
        now: now,
        customDays: 400,
      ),
      now.add(const Duration(days: 365)),
    );
  });

  test('due check respects the injected clock and never frequency', () {
    final last = DateTime(2026, 11, 29, 12);
    expect(
      schedule.isDue(
        frequency: BackupFrequency.daily,
        lastSuccessfulBackup: last,
        now: now,
      ),
      isTrue,
    );
    expect(
      schedule.isDue(
        frequency: BackupFrequency.never,
        lastSuccessfulBackup: null,
        now: now,
      ),
      isFalse,
    );
  });
}
