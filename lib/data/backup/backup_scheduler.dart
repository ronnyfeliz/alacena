import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../database/app_database.dart';
import '../logging/local_error_logger.dart';
import 'backup_schedule.dart';
import 'backup_service.dart';

const automaticBackupFrequencyKey = 'automatic_backup_frequency';
const automaticBackupCustomDaysKey = 'automatic_backup_custom_days';
const automaticBackupRetentionKey = 'automatic_backup_retention';
const automaticBackupLastSuccessKey = 'automatic_backup_last_success';
const automaticBackupLastErrorKey = 'automatic_backup_last_error';
const automaticBackupMaintenanceKey = 'automatic_backup_maintenance';
const _automaticBackupSettingsVersionKey = 'automatic_backup_settings_version';

const _backupTaskName = 'alacena.automaticBackup';
const _backupUniqueName = 'alacena.automaticBackup.periodic';
const _legacyEnabledKey = 'automatic_backup_enabled';
const _legacyFrequencyHoursKey = 'automatic_backup_frequency_hours';
const _scheduledFrequencyKey = 'automatic_backup_scheduled_frequency';
const _workerInterval = Duration(hours: 6);
const _schedule = BackupSchedule();

Future<void> migrateAutomaticBackupPreferences(
  SharedPreferences preferences,
) async {
  if (!preferences.containsKey(automaticBackupFrequencyKey)) {
    final enabled = preferences.getBool(_legacyEnabledKey) ?? true;
    final hours = preferences.getInt(_legacyFrequencyHoursKey) ?? 168;
    final frequency = !enabled
        ? BackupFrequency.never
        : hours == 24
        ? BackupFrequency.daily
        : BackupFrequency.weekly;
    await preferences.setString(automaticBackupFrequencyKey, frequency.name);
  }
  if (!preferences.containsKey(automaticBackupCustomDaysKey)) {
    await preferences.setInt(automaticBackupCustomDaysKey, 15);
  }
  final settingsVersion =
      preferences.getInt(_automaticBackupSettingsVersionKey) ?? 0;
  if (settingsVersion < 1) {
    if (preferences.getInt(automaticBackupCustomDaysKey) == 14) {
      await preferences.setInt(automaticBackupCustomDaysKey, 15);
    }
    await preferences.setInt(_automaticBackupSettingsVersionKey, 1);
  }
}

BackupFrequency backupFrequencyFromName(String? value) =>
    BackupFrequency.values.firstWhere(
      (frequency) => frequency.name == value,
      orElse: () => BackupFrequency.weekly,
    );

@pragma('vm:entry-point')
void backupCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != _backupTaskName) return true;
    return _runDueBackup();
  });
}

Future<bool> _runDueBackup() async {
  final preferences = await SharedPreferences.getInstance();
  if (preferences.getBool(automaticBackupMaintenanceKey) ?? false) return true;
  final frequency = backupFrequencyFromName(
    preferences.getString(automaticBackupFrequencyKey),
  );
  final lastBackup = DateTime.tryParse(
    preferences.getString(automaticBackupLastSuccessKey) ?? '',
  );
  final customDays = preferences.getInt(automaticBackupCustomDaysKey) ?? 15;
  if (!_schedule.isDue(
    frequency: frequency,
    lastSuccessfulBackup: lastBackup,
    now: DateTime.now(),
    customDays: customDays,
  )) {
    return true;
  }

  final database = AppDatabase.background();
  try {
    final service = BackupService(database);
    await service.createBackupWithRetention(
      kind: BackupKind.automatic,
      automaticRetentionCount:
          (preferences.getInt(automaticBackupRetentionKey) ?? 7).clamp(1, 30),
    );
    await preferences.setString(
      automaticBackupLastSuccessKey,
      DateTime.now().toUtc().toIso8601String(),
    );
    await preferences.remove(automaticBackupLastErrorKey);
    return true;
  } catch (error, stackTrace) {
    debugPrint('Automatic backup failed: $error\n$stackTrace');
    await LocalErrorLogger.record(error, stackTrace);
    await preferences.setString(automaticBackupLastErrorKey, 'ALA-BK-001');
    return false;
  } finally {
    await database.close();
  }
}

class BackupScheduler {
  const BackupScheduler();

  Future<void> initialize() async {
    await Workmanager().initialize(backupCallbackDispatcher);
    final preferences = await SharedPreferences.getInstance();
    await _migrateLegacyPreferences(preferences);
    await preferences.setBool(automaticBackupMaintenanceKey, false);
    await refresh();
    await _runDueBackup();
  }

  Future<void> _migrateLegacyPreferences(SharedPreferences preferences) async {
    await migrateAutomaticBackupPreferences(preferences);
    if (!preferences.containsKey(automaticBackupRetentionKey)) {
      await preferences.setInt(automaticBackupRetentionKey, 7);
    }
  }

  Future<void> refresh() async {
    final preferences = await SharedPreferences.getInstance();
    await _migrateLegacyPreferences(preferences);
    final frequency = backupFrequencyFromName(
      preferences.getString(automaticBackupFrequencyKey),
    );
    if (frequency == BackupFrequency.never) {
      await Workmanager().cancelByUniqueName(_backupUniqueName);
      await preferences.remove(_scheduledFrequencyKey);
      return;
    }
    final customDays = preferences.getInt(automaticBackupCustomDaysKey) ?? 15;
    if (frequency == BackupFrequency.custom &&
        (customDays < 1 || customDays > 365)) {
      throw ArgumentError.value(
        customDays,
        'customDays',
        'Must be between 1 and 365.',
      );
    }
    final scheduledFrequency = '${frequency.name}:$customDays';
    if (await Workmanager().isScheduledByUniqueName(_backupUniqueName) &&
        preferences.getString(_scheduledFrequencyKey) == scheduledFrequency) {
      return;
    }
    await Workmanager().registerPeriodicTask(
      _backupUniqueName,
      _backupTaskName,
      frequency: _workerInterval,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );
    await preferences.setString(_scheduledFrequencyKey, scheduledFrequency);
  }

  Future<void> pauseForMaintenance() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(automaticBackupMaintenanceKey, true);
    await Workmanager().cancelByUniqueName(_backupUniqueName);
  }

  Future<void> resumeAfterMaintenance() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(automaticBackupMaintenanceKey, false);
    await refresh();
  }
}
