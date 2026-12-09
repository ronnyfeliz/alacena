import 'dart:io';
import 'dart:convert';

import 'package:alacena/data/backup/backup_service.dart';
import 'package:alacena/data/database/app_database.dart';
import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    sqfliteFfiInit();
  });

  test(
    'imports a version 3 backup and migrates both item tables to version 4',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'alacena-backup-v3-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final legacyPath = p.join(directory.path, 'legacy-v3.sqlite');
      final legacy = await databaseFactoryFfi.openDatabase(
        legacyPath,
        options: OpenDatabaseOptions(
          version: 3,
          onCreate: (db, version) async {
            await AppDatabase.createSchema(db);
            await db.execute('ALTER TABLE pantry_items DROP COLUMN note');
            await db.execute('ALTER TABLE shopping_items DROP COLUMN note');
          },
        ),
      );
      await legacy.insert('pantry_items', {
        'id': 'legacy-pantry',
        'name': 'auyama',
        'category': 'víveres',
        'quantity': 2,
        'unit': 'unidad',
        'created_at': '2026-03-19T00:00:00.000Z',
        'updated_at': '2026-03-19T00:00:00.000Z',
      });
      await legacy.insert('shopping_items', {
        'id': 'legacy-shopping',
        'name': 'arroz',
        'quantity': 1,
        'unit': 'kg',
        'created_at': '2026-03-19T00:00:00.000Z',
        'updated_at': '2026-03-19T00:00:00.000Z',
      });
      await legacy.close();

      final databaseBytes = await File(legacyPath).readAsBytes();
      final manifest = {
        'formatVersion': 2,
        'schemaVersion': 3,
        'automatic': false,
        'backupType': 'manual',
        'createdAt': DateTime.utc(2026, 3, 19).toIso8601String(),
        'sha256': sha256.convert(databaseBytes).toString(),
        'photos': <Object>[],
      };
      final archive = Archive()
        ..addFile(
          ArchiveFile('alacena.sqlite', databaseBytes.length, databaseBytes),
        )
        ..addFile(
          ArchiveFile(
            'manifest.json',
            utf8.encode(jsonEncode(manifest)).length,
            utf8.encode(jsonEncode(manifest)),
          ),
        );
      final bytes = ZipEncoder().encode(archive);
      final database = AppDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePathOverride: p.join(directory.path, 'current.sqlite'),
      );
      addTearDown(database.close);
      final service = BackupService(
        database,
        directoryProvider: () async =>
            Directory(p.join(directory.path, 'backups')),
        temporaryDirectoryProvider: () async => Directory(directory.path),
        photoDirectoryProvider: () async =>
            Directory(p.join(directory.path, 'photos')),
      );

      await service.restoreBackup(bytes);

      final restored = await database.database;
      expect(await restored.getVersion(), AppDatabase.schemaVersion);
      expect((await restored.query('pantry_items')).single['name'], 'auyama');
      expect((await restored.query('shopping_items')).single['name'], 'arroz');
      expect((await restored.query('shopping_items')).single['note'], isNull);
    },
  );

  test('rejects backup ZIP entries with traversal paths', () async {
    final directory = await Directory.systemTemp.createTemp(
      'alacena-invalid-zip-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final service = BackupService(
      AppDatabase(),
      directoryProvider: () async => directory,
    );
    final archive = Archive()
      ..addFile(ArchiveFile('../outside.sqlite', 1, [1]));
    final bytes = ZipEncoder().encode(archive);

    await expectLater(
      service.restoreBackup(bytes),
      throwsA(isA<FormatException>()),
    );
  });

  test('restore waits for an active backup operation lock', () async {
    final directory = await Directory.systemTemp.createTemp(
      'alacena-backup-lock-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final database = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePathOverride: p.join(directory.path, 'alacena.db'),
    );
    addTearDown(database.close);
    final service = BackupService(
      database,
      directoryProvider: () async => directory,
      temporaryDirectoryProvider: () async => directory,
      photoDirectoryProvider: () async =>
          Directory(p.join(directory.path, 'photos')),
    );
    final backupDirectory = await service.backupDirectory;
    final lock = File(p.join(backupDirectory.path, '.database-operation.lock'));
    await lock.create(exclusive: true);

    final restore = service.restoreBackup([]);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await lock.delete();

    await expectLater(restore, throwsA(isA<FormatException>()));
  });

  test(
    'restore recovers an abandoned lock from a terminated operation',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'alacena-stale-lock-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final database = AppDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePathOverride: p.join(directory.path, 'alacena.db'),
      );
      addTearDown(database.close);
      final service = BackupService(
        database,
        directoryProvider: () async => directory,
        temporaryDirectoryProvider: () async => directory,
        photoDirectoryProvider: () async =>
            Directory(p.join(directory.path, 'photos')),
      );
      final backupDirectory = await service.backupDirectory;
      final lock = File(
        p.join(backupDirectory.path, '.database-operation.lock'),
      );
      await lock.writeAsString('abandoned');
      await lock.setLastModified(
        DateTime.now().subtract(const Duration(minutes: 3)),
      );

      await expectLater(
        service.restoreBackup([]),
        throwsA(isA<FormatException>()),
      );
      expect(await lock.exists(), isFalse);
    },
  );

  test('rejects unexpected files in a backup archive', () async {
    final directory = await Directory.systemTemp.createTemp(
      'alacena-unexpected-zip-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final service = BackupService(
      AppDatabase(),
      directoryProvider: () async => directory,
    );
    final archive = Archive()..addFile(ArchiveFile('unexpected.bin', 1, [1]));
    final bytes = ZipEncoder().encode(archive);

    await expectLater(
      service.restoreBackup(bytes),
      throwsA(isA<FormatException>()),
    );
  });

  test('rejects archives missing database and manifest', () async {
    final directory = await Directory.systemTemp.createTemp(
      'alacena-empty-zip-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final service = BackupService(
      AppDatabase(),
      directoryProvider: () async => directory,
    );
    final bytes = ZipEncoder().encode(Archive());

    await expectLater(
      service.restoreBackup(bytes),
      throwsA(isA<FormatException>()),
    );
  });

  test('creates and restores a consistent database snapshot', () async {
    final directory = await Directory.systemTemp.createTemp('alacena-backup-');
    addTearDown(() => directory.delete(recursive: true));
    final photoDirectory = Directory(p.join(directory.path, 'photos'));
    await photoDirectory.create();
    final originalPhoto = File(p.join(photoDirectory.path, 'original.jpg'));
    await originalPhoto.writeAsBytes([1, 2, 3, 4]);
    final database = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePathOverride: p.join(directory.path, 'alacena.db'),
    );
    addTearDown(database.close);
    final db = await database.database;
    await db.insert('pantry_items', {
      'id': 'pantry-uuid',
      'name': 'yuca',
      'category': 'víveres',
      'quantity': 2,
      'unit': 'unidad',
      'note': '  para el sancocho\u200B  ',
      'photo_path': originalPhoto.path,
      'created_at': '2026-03-19T00:00:00.000Z',
      'updated_at': '2026-03-19T00:00:00.000Z',
    });
    await db.insert('shopping_items', {
      'id': 'shopping-note',
      'name': 'arroz',
      'quantity': 1,
      'unit': 'kg',
      'note': 'para moro',
      'created_at': '2026-03-19T00:00:00.000Z',
      'updated_at': '2026-03-19T00:00:00.000Z',
    });
    await db.insert('purchase_history', {
      'id': 'purchase-history-roundtrip',
      'product': 'yuca',
      'quantity': 1,
      'unit': 'unidad',
      'presentation': 'Fresca',
      'category': 'víveres',
      'note': '  para el sancocho\u200B  ',
      'purchased_at': '2026-03-19T00:00:00.000Z',
      'price_cents': null,
      'currency': 'DOP',
      'shopping_item_id': 'shopping-note',
      'pantry_item_id': 'pantry-uuid',
      'pantry_created': 0,
      'quantity_added': 1,
      'pantry_updated_at': '2026-03-19T00:00:00.000Z',
      'created_at': '2026-03-19T00:00:00.000Z',
      'updated_at': '2026-03-19T00:00:00.000Z',
    });
    final service = BackupService(
      database,
      directoryProvider: () async => directory,
      temporaryDirectoryProvider: () async => directory,
      photoDirectoryProvider: () async => photoDirectory,
    );

    final backup = await service.createBackup();
    final metadata = service.inspectBackup(await backup.readAsBytes());
    expect(metadata.schemaVersion, AppDatabase.schemaVersion);
    expect(metadata.photoCount, 1);
    await db.update(
      'pantry_items',
      {'quantity': 8},
      where: 'id = ?',
      whereArgs: ['pantry-uuid'],
    );
    await service.restoreBackup(await backup.readAsBytes());

    final restored = await (await database.database).query(
      'pantry_items',
      where: 'id = ?',
      whereArgs: ['pantry-uuid'],
    );
    expect(restored.single['quantity'], 2);
    expect(restored.single['note'], 'para el sancocho');
    final restoredShopping = await (await database.database).query(
      'shopping_items',
      where: 'id = ?',
      whereArgs: ['shopping-note'],
    );
    expect(restoredShopping.single['note'], 'para moro');
    final restoredHistory = await (await database.database).query(
      'purchase_history',
      where: 'id = ?',
      whereArgs: ['purchase-history-roundtrip'],
    );
    expect(restoredHistory.single['product'], 'yuca');
    expect(restoredHistory.single['presentation'], 'Fresca');
    expect(restoredHistory.single['note'], 'para el sancocho');
    final restoredPhoto = File(restored.single['photo_path']! as String);
    expect(await restoredPhoto.exists(), isTrue);
    expect(await restoredPhoto.readAsBytes(), [1, 2, 3, 4]);

    await (await database.database).update(
      'purchase_history',
      {'note': 'a' * 301},
      where: 'id = ?',
      whereArgs: ['purchase-history-roundtrip'],
    );
    final oversizedHistoryBackup = await service.createBackup();
    await expectLater(
      service.restoreBackup(await oversizedHistoryBackup.readAsBytes()),
      throwsA(isA<FormatException>()),
    );
    await (await database.database).update(
      'purchase_history',
      {'note': 'para el sancocho'},
      where: 'id = ?',
      whereArgs: ['purchase-history-roundtrip'],
    );

    await (await database.database).update(
      'pantry_items',
      {'note': 'a' * 301},
      where: 'id = ?',
      whereArgs: ['pantry-uuid'],
    );
    final oversizedBackup = await service.createBackup();
    await expectLater(
      service.restoreBackup(await oversizedBackup.readAsBytes()),
      throwsA(isA<FormatException>()),
    );
    await (await database.database).execute(
      "UPDATE pantry_items SET note = X'0102' WHERE id = 'pantry-uuid'",
    );
    final invalidTypeBackup = await service.createBackup();
    await expectLater(
      service.restoreBackup(await invalidTypeBackup.readAsBytes()),
      throwsA(isA<FormatException>()),
    );
  });

  test(
    'a corrupt staged database does not replace existing user data',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'alacena-corrupt-restore-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final database = AppDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePathOverride: p.join(directory.path, 'alacena.db'),
      );
      addTearDown(database.close);
      final db = await database.database;
      await db.insert('pantry_items', {
        'id': 'existing-item',
        'name': 'yuca',
        'category': 'víveres',
        'quantity': 1,
        'unit': 'unidad',
        'created_at': '2026-03-19T00:00:00.000Z',
        'updated_at': '2026-03-19T00:00:00.000Z',
      });
      final service = BackupService(
        database,
        directoryProvider: () async => directory,
        temporaryDirectoryProvider: () async => directory,
        photoDirectoryProvider: () async =>
            Directory(p.join(directory.path, 'photos')),
      );
      final validBackup = await service.createBackup();
      final archive = ZipDecoder().decodeBytes(await validBackup.readAsBytes());
      final corruptDatabase = [1, 2, 3, 4];
      final manifest =
          jsonDecode(
                utf8.decode(
                  archive.files
                      .singleWhere((file) => file.name == 'manifest.json')
                      .content,
                ),
              )
              as Map<String, Object?>;
      manifest['sha256'] = sha256.convert(corruptDatabase).toString();
      final corrupted = Archive()
        ..addFile(
          ArchiveFile(
            'alacena.sqlite',
            corruptDatabase.length,
            corruptDatabase,
          ),
        )
        ..addFile(
          ArchiveFile(
            'manifest.json',
            utf8.encode(jsonEncode(manifest)).length,
            utf8.encode(jsonEncode(manifest)),
          ),
        );

      await expectLater(
        service.restoreBackup(ZipEncoder().encode(corrupted)),
        throwsA(anything),
      );
      final existing = await (await database.database).query(
        'pantry_items',
        where: 'id = ?',
        whereArgs: ['existing-item'],
      );
      expect(existing.single['name'], 'yuca');
    },
  );

  test('retention only deletes older automatic backups', () async {
    final directory = await Directory.systemTemp.createTemp(
      'alacena-retention-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final database = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePathOverride: p.join(directory.path, 'alacena.db'),
    );
    addTearDown(database.close);
    await database.database;
    final service = BackupService(
      database,
      directoryProvider: () async => directory,
      temporaryDirectoryProvider: () async => directory,
      photoDirectoryProvider: () async =>
          Directory(p.join(directory.path, 'photos')),
    );

    await service.createBackup(automatic: true);
    await Future<void>.delayed(const Duration(milliseconds: 2));
    await service.createBackup(automatic: true);
    final manual = await service.createBackup();
    await service.pruneAutomaticBackups(1);

    final remaining = Directory(p.join(directory.path, 'backups'))
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith(BackupService.extension))
        .toList();
    expect(remaining, hasLength(2));
    expect(remaining.any((file) => file.path == manual.path), isTrue);
    expect(
      remaining.where(
        (file) => p.basename(file.path).startsWith('alacena_auto_'),
      ),
      hasLength(1),
    );
    final events = await (await database.database).query(
      'notification_events',
      where: 'event_type = ?',
      whereArgs: ['automatic_backup_deleted'],
    );
    expect(events, hasLength(1));
    expect(events.single['retention_limit'], 1);
  });

  test('automatic retention supports limits one, three, and seven', () async {
    final directory = await Directory.systemTemp.createTemp(
      'alacena-retention-limits-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final database = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePathOverride: p.join(directory.path, 'alacena.db'),
    );
    addTearDown(database.close);
    await database.database;
    final service = BackupService(
      database,
      directoryProvider: () async => directory,
      temporaryDirectoryProvider: () async => directory,
      photoDirectoryProvider: () async =>
          Directory(p.join(directory.path, 'photos')),
    );

    Future<void> createAutomaticBackups(int count) async {
      for (var index = 0; index < count; index++) {
        await service.createBackup(automatic: true);
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }
    }

    await createAutomaticBackups(7);
    expect(await service.pruneAutomaticBackups(3), 4);
    expect(await service.countValidAutomaticBackups(), 3);

    expect(await service.pruneAutomaticBackups(1), 2);
    expect(await service.countValidAutomaticBackups(), 1);

    await createAutomaticBackups(6);
    expect(await service.pruneAutomaticBackups(7), 0);
    expect(await service.countValidAutomaticBackups(), 7);
    expect(await service.pruneAutomaticBackups(30), 0);
    await expectLater(service.pruneAutomaticBackups(31), throwsArgumentError);
    await expectLater(
      service.createBackupWithRetention(
        kind: BackupKind.automatic,
        automaticRetentionCount: 31,
      ),
      throwsArgumentError,
    );
  });

  test(
    'retention restores a backup if its deletion event cannot be saved',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'alacena-retention-event-failure-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final database = AppDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePathOverride: p.join(directory.path, 'alacena.db'),
      );
      addTearDown(database.close);
      final db = await database.database;
      final service = BackupService(
        database,
        directoryProvider: () async => directory,
        temporaryDirectoryProvider: () async => directory,
        photoDirectoryProvider: () async =>
            Directory(p.join(directory.path, 'photos')),
      );
      await service.createBackup(automatic: true);
      await Future<void>.delayed(const Duration(milliseconds: 2));
      await service.createBackup(automatic: true);
      await db.execute('''
      CREATE TRIGGER reject_retention_event
      BEFORE INSERT ON notification_events
      BEGIN
        SELECT RAISE(FAIL, 'event write rejected');
      END
    ''');

      await expectLater(
        service.pruneAutomaticBackups(1),
        throwsA(isA<Exception>()),
      );

      expect(await service.countValidAutomaticBackups(), 2);
      expect(
        Directory(p.join(directory.path, 'backups'))
            .listSync()
            .whereType<File>()
            .where((file) => file.path.endsWith('.retention-rollback')),
        isEmpty,
      );
    },
  );

  test(
    'failed automatic backup creation does not rotate valid backups',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'alacena-retention-failure-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final database = AppDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePathOverride: p.join(directory.path, 'alacena.db'),
      );
      addTearDown(database.close);
      final db = await database.database;
      final service = BackupService(
        database,
        directoryProvider: () async => directory,
        temporaryDirectoryProvider: () async => directory,
        photoDirectoryProvider: () async =>
            Directory(p.join(directory.path, 'photos')),
      );
      await service.createBackup(automatic: true);
      await db.insert('pantry_items', {
        'id': 'missing-photo',
        'name': 'auyama',
        'category': 'víveres',
        'quantity': 1,
        'unit': 'unidad',
        'photo_path': p.join(directory.path, 'missing.jpg'),
        'created_at': DateTime.now().toUtc().toIso8601String(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });

      await expectLater(
        service.createBackupWithRetention(
          kind: BackupKind.automatic,
          automaticRetentionCount: 1,
        ),
        throwsA(isA<FileSystemException>()),
      );
      expect(await service.countValidAutomaticBackups(), 1);
    },
  );

  test('manual exports keep the five most recent files', () async {
    final directory = await Directory.systemTemp.createTemp(
      'alacena-manual-retention-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final database = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePathOverride: p.join(directory.path, 'alacena.db'),
    );
    addTearDown(database.close);
    await database.database;
    final service = BackupService(
      database,
      directoryProvider: () async => directory,
      temporaryDirectoryProvider: () async => directory,
      photoDirectoryProvider: () async =>
          Directory(p.join(directory.path, 'photos')),
    );

    for (var index = 0; index < 6; index++) {
      await service.createBackup();
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }

    final manualFiles = Directory(p.join(directory.path, 'backups'))
        .listSync()
        .whereType<File>()
        .where((file) => p.basename(file.path).startsWith('alacena_manual_'));
    expect(manualFiles, hasLength(5));
  });
}
