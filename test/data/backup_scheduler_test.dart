import 'package:alacena/data/backup/backup_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('migrates the former 14-day default to 15 days once', () async {
    SharedPreferences.setMockInitialValues({
      automaticBackupFrequencyKey: 'custom',
      automaticBackupCustomDaysKey: 14,
    });
    final preferences = await SharedPreferences.getInstance();

    await migrateAutomaticBackupPreferences(preferences);

    expect(preferences.getString(automaticBackupFrequencyKey), 'custom');
    expect(preferences.getInt(automaticBackupCustomDaysKey), 15);
  });

  test('preserves a custom interval after the settings migration', () async {
    SharedPreferences.setMockInitialValues({
      automaticBackupFrequencyKey: 'custom',
      automaticBackupCustomDaysKey: 14,
      'automatic_backup_settings_version': 1,
    });
    final preferences = await SharedPreferences.getInstance();

    await migrateAutomaticBackupPreferences(preferences);

    expect(preferences.getInt(automaticBackupCustomDaysKey), 14);
  });
}
