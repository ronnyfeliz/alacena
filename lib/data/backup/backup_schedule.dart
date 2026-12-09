enum BackupFrequency {
  never,
  daily,
  everyFiveDays,
  weekly,
  everyTenDays,
  everyFifteenDays,
  monthly,
  everyThreeMonths,
  custom,
}

class BackupSchedule {
  const BackupSchedule();

  DateTime? nextBackup({
    required BackupFrequency frequency,
    required DateTime? lastSuccessfulBackup,
    required DateTime now,
    int customDays = 1,
  }) {
    if (frequency == BackupFrequency.never) return null;
    final last = lastSuccessfulBackup;
    if (last == null) return now;
    return switch (frequency) {
      BackupFrequency.never => null,
      BackupFrequency.daily => last.add(const Duration(days: 1)),
      BackupFrequency.everyFiveDays => last.add(const Duration(days: 5)),
      BackupFrequency.weekly => last.add(const Duration(days: 7)),
      BackupFrequency.everyTenDays => last.add(const Duration(days: 10)),
      BackupFrequency.everyFifteenDays => last.add(const Duration(days: 15)),
      BackupFrequency.monthly => _addMonths(last, 1),
      BackupFrequency.everyThreeMonths => _addMonths(last, 3),
      BackupFrequency.custom => last.add(
        Duration(days: customDays.clamp(1, 365)),
      ),
    };
  }

  bool isDue({
    required BackupFrequency frequency,
    required DateTime? lastSuccessfulBackup,
    required DateTime now,
    int customDays = 1,
  }) {
    final next = nextBackup(
      frequency: frequency,
      lastSuccessfulBackup: lastSuccessfulBackup,
      now: now,
      customDays: customDays,
    );
    return next != null && !next.isAfter(now);
  }

  DateTime _addMonths(DateTime date, int months) {
    final monthIndex = date.year * 12 + date.month - 1 + months;
    final year = monthIndex ~/ 12;
    final month = monthIndex % 12 + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    final day = date.day.clamp(1, lastDay);
    return date.isUtc
        ? DateTime.utc(
            year,
            month,
            day,
            date.hour,
            date.minute,
            date.second,
            date.millisecond,
            date.microsecond,
          )
        : DateTime(
            year,
            month,
            day,
            date.hour,
            date.minute,
            date.second,
            date.millisecond,
            date.microsecond,
          );
  }
}
