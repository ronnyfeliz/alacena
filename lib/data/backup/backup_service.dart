import 'dart:async';
import 'dart:developer' as developer;
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../logging/local_error_logger.dart';
import '../../domain/validation/input_validation.dart';

enum BackupKind { automatic, manual, safety }

class BackupMetadata {
  const BackupMetadata({
    required this.createdAt,
    required this.schemaVersion,
    required this.kind,
    required this.photoCount,
    required this.includesPhotos,
  });

  final DateTime createdAt;
  final int schemaVersion;
  final BackupKind kind;
  bool get automatic => kind == BackupKind.automatic;
  final int photoCount;
  final bool includesPhotos;
}

class _PhotoReference {
  const _PhotoReference({
    required this.table,
    required this.id,
    required this.archiveName,
  });

  final String table;
  final String id;
  final String archiveName;
}

class _DecodedBackup {
  const _DecodedBackup(
    this.databaseBytes,
    this.metadata,
    this.photos,
    this.photoReferences,
  );

  final List<int> databaseBytes;
  final BackupMetadata metadata;
  final Map<String, List<int>> photos;
  final List<_PhotoReference> photoReferences;
}

class BackupService {
  BackupService(
    this._database, {
    Future<Directory> Function()? directoryProvider,
    Future<Directory> Function()? temporaryDirectoryProvider,
    Future<Directory> Function()? photoDirectoryProvider,
  }) : _directoryProvider = directoryProvider ?? getApplicationSupportDirectory,
       _temporaryDirectoryProvider =
           temporaryDirectoryProvider ?? getTemporaryDirectory,
       _photoDirectoryProvider =
           photoDirectoryProvider ?? _defaultPhotoDirectory;

  static const extension = '.alacena';
  static const maxArchiveBytes = 64 * 1024 * 1024;
  static const _maxExpandedBytes = 128 * 1024 * 1024;
  static const _maxEntries = 1002;
  static const _maxPhotoReferences = 10000;
  static const _manualRetentionCount = 5;
  static const _formatVersion = 2;
  static const _databaseName = 'alacena.sqlite';
  static const _operationLockTimeout = Duration(minutes: 2);
  static const _staleOperationLockAge = Duration(minutes: 2);
  static const _operationLockHeartbeat = Duration(seconds: 20);
  static final _photoEntryPattern = RegExp(
    r'^photo_[a-f0-9]{64}\.(jpg|jpeg|png|webp|heic)$',
  );
  final AppDatabase _database;
  final Future<Directory> Function() _directoryProvider;
  final Future<Directory> Function() _temporaryDirectoryProvider;
  final Future<Directory> Function() _photoDirectoryProvider;

  Future<Directory> get backupDirectory async {
    final support = await _directoryProvider();
    final directory = Directory(p.join(support.path, 'backups'));
    await directory.create(recursive: true);
    return directory;
  }

  Future<File> createBackup({bool automatic = false}) =>
      createBackupWithRetention(
        kind: automatic ? BackupKind.automatic : BackupKind.manual,
      );

  Future<File> createBackupWithRetention({
    required BackupKind kind,
    int automaticRetentionCount = 7,
  }) => _withOperationLock(
    () => _createBackup(
      kind: kind,
      automaticRetentionCount: automaticRetentionCount,
    ),
  );

  Future<File> _createBackup({
    required BackupKind kind,
    int automaticRetentionCount = 7,
  }) async {
    if (kind == BackupKind.automatic &&
        (automaticRetentionCount < 1 || automaticRetentionCount > 30)) {
      throw ArgumentError.value(
        automaticRetentionCount,
        'automaticRetentionCount',
        'Automatic backup retention must be between 1 and 30.',
      );
    }
    final directory = await backupDirectory;
    final now = DateTime.now().toUtc();
    final stamp = now.toIso8601String().replaceAll(':', '-');
    final prefix = switch (kind) {
      BackupKind.automatic => 'alacena_auto_',
      BackupKind.manual => 'alacena_manual_',
      BackupKind.safety => 'alacena_safety_',
    };
    final target = File(p.join(directory.path, '$prefix$stamp$extension'));
    final temporaryArchive = File('${target.path}.tmp');
    final snapshot = File(p.join(directory.path, 'snapshot-$stamp.sqlite'));
    try {
      await _database.copyConsistentSnapshot(snapshot.path);
      if (await snapshot.length() > _maxExpandedBytes) {
        throw const FormatException(
          'La base de datos supera el límite de 128 MB.',
        );
      }
      final databaseBytes = await snapshot.readAsBytes();
      final photoDirectory = await _photoDirectoryProvider();
      final snapshotDatabase = await _database.openReadOnlyDatabase(
        snapshot.path,
      );
      final photoData = <String, List<int>>{};
      final photoReferences = <Map<String, String>>[];
      final photoPaths = <String, String>{};
      var photoBytesSize = 0;
      late final Map<String, int> tableCounts;
      try {
        final integrity = await snapshotDatabase.rawQuery(
          'PRAGMA integrity_check',
        );
        final version = await snapshotDatabase.rawQuery('PRAGMA user_version');
        if (integrity.isEmpty ||
            integrity.first.values.first != 'ok' ||
            version.isEmpty ||
            version.first.values.first != AppDatabase.schemaVersion) {
          throw const FormatException(
            'La copia de la base de datos no superó la validación.',
          );
        }
        final tables = await snapshotDatabase.rawQuery(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name NOT LIKE 'sqlite_%' ORDER BY name",
        );
        tableCounts = {
          for (final row in tables)
            row['name']! as String: Sqflite.firstIntValue(
              await snapshotDatabase.rawQuery(
                'SELECT COUNT(*) FROM "${row['name']}"',
              ),
            )!,
        };
        for (final table in ['pantry_items', 'shopping_items']) {
          final rows = await snapshotDatabase.query(
            table,
            columns: ['id', 'photo_path'],
          );
          for (final row in rows) {
            final photoPath = row['photo_path'];
            if (photoPath is! String || photoPath.isEmpty) continue;
            var archiveName = photoPaths[photoPath];
            if (archiveName == null) {
              final source = File(photoPath);
              if (!await source.exists()) {
                throw const FileSystemException(
                  'Una fotografía referenciada no está disponible.',
                );
              }
              final basePath = await photoDirectory.resolveSymbolicLinks();
              final sourcePath = await source.resolveSymbolicLinks();
              if (!p.isWithin(basePath, sourcePath)) {
                throw const FileSystemException(
                  'La ruta de una fotografía no es segura.',
                );
              }
              final extension = p.extension(sourcePath).toLowerCase();
              if (!const [
                '.jpg',
                '.jpeg',
                '.png',
                '.webp',
                '.heic',
              ].contains(extension)) {
                throw const FileSystemException(
                  'El formato de una fotografía no es compatible.',
                );
              }
              final sourceSize = await source.length();
              if (databaseBytes.length + photoBytesSize + sourceSize >
                  _maxExpandedBytes) {
                throw const FormatException(
                  'Las fotografías superan el límite de 128 MB.',
                );
              }
              final bytes = await File(sourcePath).readAsBytes();
              final hash = sha256.convert(bytes).toString();
              archiveName = 'photo_$hash$extension';
              photoPaths[photoPath] = archiveName;
              if (!photoData.containsKey(archiveName)) {
                photoData[archiveName] = bytes;
                photoBytesSize += bytes.length;
              }
            }
            if (photoReferences.length >= _maxPhotoReferences) {
              throw const FormatException(
                'La copia contiene demasiadas referencias a fotografías.',
              );
            }
            photoReferences.add({
              'table': table,
              'id': row['id']! as String,
              'name': archiveName,
            });
          }
        }
      } finally {
        await snapshotDatabase.close();
      }
      if (databaseBytes.length + photoBytesSize > _maxExpandedBytes ||
          photoData.length + 2 > _maxEntries) {
        throw const FormatException(
          'La copia contiene demasiados datos o fotografías.',
        );
      }
      final manifestBytes = utf8.encode(
        jsonEncode(<String, Object>{
          'formatVersion': _formatVersion,
          'schemaVersion': AppDatabase.schemaVersion,
          'createdAt': now.toIso8601String(),
          'automatic': kind == BackupKind.automatic,
          'backupType': kind.name,
          'sha256': sha256.convert(databaseBytes).toString(),
          'tableCounts': tableCounts,
          'photos': photoReferences,
        }),
      );
      if (databaseBytes.length + photoBytesSize + manifestBytes.length >
          _maxExpandedBytes) {
        throw const FormatException(
          'El contenido descomprimido supera el límite de 128 MB.',
        );
      }
      final archive = Archive()
        ..addFile(
          ArchiveFile(_databaseName, databaseBytes.length, databaseBytes),
        )
        ..addFile(
          ArchiveFile('manifest.json', manifestBytes.length, manifestBytes),
        );
      for (final photo in photoData.entries) {
        archive.addFile(
          ArchiveFile(photo.key, photo.value.length, photo.value),
        );
      }
      final encoded = ZipEncoder().encode(archive);
      if (encoded.length > maxArchiveBytes) {
        throw const FormatException('La copia supera el límite permitido.');
      }
      if (await temporaryArchive.exists()) await temporaryArchive.delete();
      await temporaryArchive.writeAsBytes(encoded, flush: true);
      final validated = _decodeBackup(await temporaryArchive.readAsBytes());
      if (validated.metadata.schemaVersion != AppDatabase.schemaVersion) {
        throw const FormatException(
          'La copia temporal no superó la validación final.',
        );
      }
      await temporaryArchive.rename(target.path);
      switch (kind) {
        case BackupKind.automatic:
          await _retainLatestValid(kind, automaticRetentionCount);
        case BackupKind.manual:
          await _retainLatestValid(kind, _manualRetentionCount);
        case BackupKind.safety:
          await _retainLatestValid(kind, 2);
      }
      return target;
    } finally {
      if (await temporaryArchive.exists()) await temporaryArchive.delete();
      if (await snapshot.exists()) await snapshot.delete();
    }
  }

  BackupMetadata inspectBackup(List<int> archiveBytes) =>
      _decodeBackup(archiveBytes).metadata;

  _DecodedBackup _decodeBackup(List<int> archiveBytes) {
    if (archiveBytes.isEmpty || archiveBytes.length > maxArchiveBytes) {
      throw const FormatException('El archivo no es válido o supera 64 MB.');
    }
    final archive = ZipDecoder().decodeBytes(
      archiveBytes,
      verify: true,
      throwOnError: true,
    );
    if (archive.files.length > _maxEntries) {
      throw const FormatException('La copia contiene demasiados archivos.');
    }
    final files = <String, List<int>>{};
    var expandedSize = 0;
    for (final entry in archive.files) {
      if (entry.name != _databaseName &&
          entry.name != 'manifest.json' &&
          !_photoEntryPattern.hasMatch(entry.name)) {
        throw const FormatException('La copia contiene archivos inesperados.');
      }
      if (!entry.isFile ||
          entry.name.contains('/') ||
          entry.name.contains(r'\') ||
          entry.name == '.' ||
          entry.name == '..' ||
          files.containsKey(entry.name)) {
        throw const FormatException('La copia contiene rutas no permitidas.');
      }
      if (entry.size > _maxExpandedBytes - expandedSize) {
        throw const FormatException('La copia excede el tamaño descomprimido.');
      }
      final content = entry.content;
      expandedSize += content.length;
      if (expandedSize > _maxExpandedBytes) {
        throw const FormatException('La copia excede el tamaño descomprimido.');
      }
      files[entry.name] = content;
    }
    final databaseBytes = files[_databaseName];
    final manifestBytes = files['manifest.json'];
    if (databaseBytes == null || manifestBytes == null) {
      throw const FormatException('La copia no contiene los datos requeridos.');
    }
    final decoded = jsonDecode(utf8.decode(manifestBytes));
    if (decoded is! Map<String, dynamic> ||
        decoded['formatVersion'] is! int ||
        (decoded['formatVersion'] != 1 &&
            decoded['formatVersion'] != _formatVersion) ||
        decoded['schemaVersion'] is! int ||
        (decoded['schemaVersion'] as int) < 1 ||
        (decoded['schemaVersion'] as int) > AppDatabase.schemaVersion ||
        decoded['automatic'] is! bool ||
        (decoded['backupType'] != null &&
            !BackupKind.values.any(
              (kind) => kind.name == decoded['backupType'],
            )) ||
        (decoded['backupType'] == 'automatic' &&
            decoded['automatic'] != true) ||
        (decoded['backupType'] == 'manual' && decoded['automatic'] != false) ||
        (decoded['backupType'] == 'safety' && decoded['automatic'] != false) ||
        decoded['sha256'] != sha256.convert(databaseBytes).toString()) {
      throw const FormatException(
        'La copia está dañada o fue creada con una versión incompatible.',
      );
    }
    final rawPhotoReferences = decoded['photos'];
    if (decoded['formatVersion'] == _formatVersion &&
        rawPhotoReferences is! List) {
      throw const FormatException('La copia no contiene su índice de fotos.');
    }
    final photoReferences = <_PhotoReference>[];
    final referencedNames = <String>{};
    final referencedRows = <String>{};
    for (final rawReference
        in (rawPhotoReferences is List ? rawPhotoReferences : const [])) {
      if (rawReference is! Map<String, dynamic>) {
        throw const FormatException('El índice de fotos no es válido.');
      }
      final table = rawReference['table'];
      final id = rawReference['id'];
      final name = rawReference['name'];
      if ((table != 'pantry_items' && table != 'shopping_items') ||
          id is! String ||
          id.isEmpty ||
          id.length > 128 ||
          name is! String ||
          !_photoEntryPattern.hasMatch(name) ||
          !files.containsKey(name)) {
        throw const FormatException('Una referencia de foto no es válida.');
      }
      if (!referencedRows.add('$table:$id')) {
        throw const FormatException('Una referencia de foto está duplicada.');
      }
      final photoBytes = files[name]!;
      final hash = name.substring(6, 70);
      if (sha256.convert(photoBytes).toString() != hash) {
        throw const FormatException('Una fotografía de la copia está dañada.');
      }
      referencedNames.add(name);
      photoReferences.add(
        _PhotoReference(table: table as String, id: id, archiveName: name),
      );
    }
    final photoFiles = files.keys.where(_photoEntryPattern.hasMatch).toSet();
    if (photoFiles.length != referencedNames.length ||
        photoFiles.difference(referencedNames).isNotEmpty) {
      throw const FormatException('La copia contiene fotos sin referencia.');
    }
    final createdAt = decoded['createdAt'] is String
        ? DateTime.tryParse(decoded['createdAt'] as String)
        : null;
    if (createdAt == null) {
      throw const FormatException('La fecha de la copia no es válida.');
    }
    final backupType = decoded['backupType'];
    final kind = backupType is String
        ? BackupKind.values.firstWhere((value) => value.name == backupType)
        : decoded['automatic'] as bool
        ? BackupKind.automatic
        : BackupKind.manual;
    return _DecodedBackup(
      databaseBytes,
      BackupMetadata(
        createdAt: createdAt,
        schemaVersion: decoded['schemaVersion'] as int,
        kind: kind,
        photoCount: photoReferences.length,
        includesPhotos: decoded['formatVersion'] == _formatVersion,
      ),
      {for (final name in photoFiles) name: files[name]!},
      photoReferences,
    );
  }

  Future<void> restoreBackup(List<int> archiveBytes) =>
      _withOperationLock(() async {
        final decoded = _decodeBackup(archiveBytes);
        await _createBackup(kind: BackupKind.safety);
        await _restoreBackup(decoded);
        await _retainLatestValid(BackupKind.safety, 2);
      });

  Future<void> _restoreBackup(_DecodedBackup decoded) async {
    final databaseBytes = decoded.databaseBytes;
    final temporaryDirectory = await _temporaryDirectoryProvider();
    final staged = File(
      p.join(
        temporaryDirectory.path,
        'alacena-restore-${DateTime.now().microsecondsSinceEpoch}.sqlite',
      ),
    );
    final createdPhotos = <File>[];
    var restored = false;
    try {
      await staged.writeAsBytes(databaseBytes, flush: true);
      final legacyCheck = await _database.openReadOnlyDatabase(staged.path);
      try {
        final integrity = await legacyCheck.rawQuery('PRAGMA integrity_check');
        final version = await legacyCheck.rawQuery('PRAGMA user_version');
        if (integrity.isEmpty ||
            integrity.first.values.first != 'ok' ||
            version.isEmpty ||
            version.first.values.first != decoded.metadata.schemaVersion) {
          throw const FormatException(
            'La versión declarada no coincide con la base de datos de la copia.',
          );
        }
      } finally {
        await legacyCheck.close();
      }
      final restoredPhotoPaths = <String, String>{};
      final writable = await _database.openWritableDatabase(staged.path);
      try {
        await _sanitizeImportedNotes(writable);
        await _sanitizeImportedHistory(writable);
        if (decoded.metadata.includesPhotos) {
          final photoDirectory = decoded.photos.isEmpty
              ? null
              : await _photoDirectoryProvider();
          if (decoded.photos.isNotEmpty) {
            await photoDirectory!.create(recursive: true);
          }
          for (final entry in decoded.photos.entries) {
            final extension = p.extension(entry.key);
            final destination = File(
              p.join(photoDirectory!.path, '${const Uuid().v4()}$extension'),
            );
            createdPhotos.add(destination);
            await destination.writeAsBytes(entry.value, flush: true);
            restoredPhotoPaths[entry.key] = destination.path;
          }
          for (final reference in decoded.photoReferences) {
            final updated = await writable.update(
              reference.table,
              {'photo_path': restoredPhotoPaths[reference.archiveName]},
              where: 'id = ?',
              whereArgs: [reference.id],
            );
            if (updated != 1) {
              throw const FormatException(
                'Una fotografía no coincide con un registro de la copia.',
              );
            }
          }
          final actualPhotoRows = <String>{};
          for (final table in ['pantry_items', 'shopping_items']) {
            final rows = await writable.query(
              table,
              columns: ['id'],
              where: 'photo_path IS NOT NULL',
            );
            actualPhotoRows.addAll(rows.map((row) => '$table:${row['id']}'));
          }
          final expectedPhotoRows = decoded.photoReferences
              .map((reference) => '${reference.table}:${reference.id}')
              .toSet();
          if (actualPhotoRows.length != expectedPhotoRows.length ||
              !actualPhotoRows.containsAll(expectedPhotoRows)) {
            throw const FormatException(
              'El índice de fotos no coincide con los registros de la copia.',
            );
          }
        }
      } finally {
        await writable.close();
      }
      final check = await _database.openReadOnlyDatabase(staged.path);
      late final List<Map<String, Object?>> integrity;
      late final List<Map<String, Object?>> version;
      try {
        integrity = await check.rawQuery('PRAGMA integrity_check');
        version = await check.rawQuery('PRAGMA user_version');
      } finally {
        await check.close();
      }
      if (integrity.isEmpty ||
          integrity.first.values.first != 'ok' ||
          version.isEmpty ||
          version.first.values.first != AppDatabase.schemaVersion) {
        throw const FormatException(
          'La base de datos de la copia no es válida.',
        );
      }
      await _database.replaceDatabaseWith(staged);
      restored = true;
    } finally {
      if (await staged.exists()) await staged.delete();
      if (!restored) {
        for (final photo in createdPhotos) {
          if (await photo.exists()) await photo.delete();
        }
      }
    }
  }

  Future<void> _sanitizeImportedNotes(Database db) async {
    for (final table in ['pantry_items', 'shopping_items']) {
      final rows = await db.query(table, columns: ['id', 'note']);
      for (final row in rows) {
        final value = row['note'];
        if (value == null) continue;
        if (value is! String) {
          throw FormatException(
            'La nota del registro ${row['id']} debe ser texto.',
          );
        }
        final validation = validateNote(value);
        if (validation.hasError) {
          throw FormatException(
            'La nota del registro ${row['id']} supera el límite permitido.',
          );
        }
        final normalized = normalizeNote(value);
        if (normalized != value) {
          await db.update(
            table,
            {'note': normalized},
            where: 'id = ?',
            whereArgs: [row['id']],
          );
        }
      }
    }
  }

  Future<void> _sanitizeImportedHistory(Database db) async {
    final rows = await db.query('purchase_history');
    for (final row in rows) {
      final id = row['id'];
      final product = row['product'];
      final quantity = row['quantity'];
      final unit = row['unit'];
      final category = row['category'];
      final purchasedAt = row['purchased_at'];
      final shoppingItemId = row['shopping_item_id'];
      final pantryItemId = row['pantry_item_id'];
      final pantryCreated = row['pantry_created'];
      final quantityAdded = row['quantity_added'];
      final pantryUpdatedAt = row['pantry_updated_at'];
      final currency = row['currency'];
      final priceCents = row['price_cents'];
      final presentation = row['presentation'];
      final validQuantity = quantity is num && unit is String
          ? validateQuantity(
              quantity == quantity.toInt()
                  ? quantity.toInt().toString()
                  : quantity.toString(),
              unit: unit,
            )
          : null;
      final validQuantityAdded = quantityAdded is num && unit is String
          ? validateQuantity(
              quantityAdded == quantityAdded.toInt()
                  ? quantityAdded.toInt().toString()
                  : quantityAdded.toString(),
              unit: unit,
            )
          : null;
      if (id is! String ||
          id.isEmpty ||
          product is! String ||
          validateName(product).hasError ||
          quantity is! num ||
          quantity <= 0 ||
          unit is! String ||
          !supportedUnits.contains(normalizeUnit(unit)) ||
          validQuantity?.hasError != false ||
          category is! String ||
          category.isEmpty ||
          purchasedAt is! String ||
          DateTime.tryParse(purchasedAt) == null ||
          shoppingItemId is! String ||
          shoppingItemId.isEmpty ||
          pantryItemId is! String ||
          pantryItemId.isEmpty ||
          (pantryCreated != 0 && pantryCreated != 1) ||
          quantityAdded is! num ||
          quantityAdded <= 0 ||
          validQuantityAdded?.hasError != false ||
          pantryUpdatedAt is! String ||
          DateTime.tryParse(pantryUpdatedAt) == null ||
          currency is! String ||
          currency.length != 3 ||
          (priceCents != null && (priceCents is! int || priceCents < 0)) ||
          (presentation != null &&
              (presentation is! String || presentation.length > 300))) {
        throw FormatException(
          'El registro de historial ${id is String ? id : ''} no es válido.',
        );
      }
      final note = row['note'];
      if (note != null) {
        if (note is! String || validateNote(note).hasError) {
          throw FormatException('La nota del registro $id no es válida.');
        }
        final normalized = normalizeNote(note);
        if (normalized != note) {
          await db.update(
            'purchase_history',
            {'note': normalized},
            where: 'id = ?',
            whereArgs: [id],
          );
        }
      }
    }
    final foreignKeyErrors = await db.rawQuery('PRAGMA foreign_key_check');
    if (foreignKeyErrors.isNotEmpty) {
      throw const FormatException(
        'El historial hace referencia a registros que no existen.',
      );
    }
  }

  Future<int> countValidAutomaticBackups() => _withOperationLock(
    () => _listValidBackups(BackupKind.automatic).then((files) => files.length),
  );

  Future<int> pruneAutomaticBackups(int count) async {
    if (count < 1 || count > 30) {
      throw ArgumentError.value(
        count,
        'count',
        'Automatic backup retention must be between 1 and 30.',
      );
    }
    return _withOperationLock(
      () => _retainLatestValid(BackupKind.automatic, count),
    );
  }

  Future<List<File>> _listFiles(BackupKind kind) async {
    final prefix = switch (kind) {
      BackupKind.automatic => 'alacena_auto_',
      BackupKind.manual => 'alacena_manual_',
      BackupKind.safety => 'alacena_safety_',
    };
    final directory = await backupDirectory;
    return directory.listSync().whereType<File>().where((file) {
      final basename = p.basename(file.path);
      return basename.startsWith(prefix) && basename.endsWith(extension);
    }).toList();
  }

  Future<List<({File file, BackupMetadata metadata})>> _listValidBackups(
    BackupKind kind,
  ) async {
    final valid = <({File file, BackupMetadata metadata})>[];
    for (final file in await _listFiles(kind)) {
      try {
        final bytes = await file.readAsBytes();
        final metadata = inspectBackup(bytes);
        if (metadata.kind == kind) valid.add((file: file, metadata: metadata));
      } catch (error, stackTrace) {
        await LocalErrorLogger.record(error, stackTrace);
      }
    }
    valid.sort((a, b) => b.metadata.createdAt.compareTo(a.metadata.createdAt));
    return valid;
  }

  Future<int> _retainLatestValid(BackupKind kind, int count) async {
    if (count < 1) {
      throw ArgumentError.value(
        count,
        'count',
        'At least one valid backup must be retained.',
      );
    }
    final backups = await _listValidBackups(kind);
    final deletions = backups.skip(count).toList();
    if (backups.length - deletions.length < 1 && backups.isNotEmpty) {
      throw StateError('Backup retention must preserve one valid backup.');
    }
    for (final backup in deletions) {
      final rollbackCopy = kind == BackupKind.automatic
          ? File('${backup.file.path}.retention-rollback')
          : null;
      if (rollbackCopy != null) {
        await backup.file.copy(rollbackCopy.path);
      }
      var preserveRollbackCopy = false;
      try {
        await backup.file.delete();
        if (kind == BackupKind.automatic) {
          await _recordAutomaticBackupDeletion(
            backup.metadata.createdAt,
            count,
          );
        }
      } catch (error, stackTrace) {
        if (rollbackCopy != null &&
            await rollbackCopy.exists() &&
            !await backup.file.exists()) {
          try {
            await rollbackCopy.rename(backup.file.path);
          } catch (restoreError, restoreStackTrace) {
            await LocalErrorLogger.record(restoreError, restoreStackTrace);
            preserveRollbackCopy = true;
            Error.throwWithStackTrace(
              StateError(
                'Backup retention failed and the deleted backup could not be restored; '
                'a recovery copy remains at ${rollbackCopy.path}.',
              ),
              stackTrace,
            );
          }
        }
        Error.throwWithStackTrace(error, stackTrace);
      } finally {
        if (!preserveRollbackCopy &&
            rollbackCopy != null &&
            await rollbackCopy.exists()) {
          await rollbackCopy.delete();
        }
      }
    }
    return deletions.length;
  }

  Future<void> _recordAutomaticBackupDeletion(
    DateTime backupDate,
    int retentionCount,
  ) async {
    final id = const Uuid().v4();
    final now = DateTime.now().toUtc().toIso8601String();
    await _database.withDatabase((db) async {
      await db.insert('notification_events', {
        'id': id,
        'event_type': 'automatic_backup_deleted',
        'affected_at': backupDate.toUtc().toIso8601String(),
        'retention_limit': retentionCount,
        'created_at': now,
        'updated_at': now,
      });
    });
  }

  Future<T> _withOperationLock<T>(Future<T> Function() operation) async {
    final directory = await backupDirectory;
    final lock = File(p.join(directory.path, '.database-operation.lock'));
    final timeout = Stopwatch()..start();
    final token = const Uuid().v4();
    while (true) {
      try {
        await lock.create(exclusive: true);
      } on FileSystemException {
        if (!await lock.exists()) rethrow;
        try {
          final lastModified = await lock.lastModified();
          if (DateTime.now().difference(lastModified) >
              _staleOperationLockAge) {
            final currentToken = await lock.readAsString();
            final confirmedModified = await lock.lastModified();
            if (currentToken != token && confirmedModified == lastModified) {
              await lock.delete();
              continue;
            }
          }
        } on FileSystemException {
          if (!await lock.exists()) continue;
          rethrow;
        }
        if (timeout.elapsed >= _operationLockTimeout) {
          throw const FileSystemException(
            'Another backup or restore operation is still running.',
          );
        }
        await Future<void>.delayed(const Duration(milliseconds: 200));
        continue;
      }
      try {
        await lock.writeAsString(token, flush: true);
      } catch (_) {
        if (await lock.exists()) await lock.delete();
        rethrow;
      }
      break;
    }
    final heartbeat = Timer.periodic(
      _operationLockHeartbeat,
      (_) => unawaited(_refreshOperationLock(lock, token)),
    );
    try {
      return await operation();
    } finally {
      heartbeat.cancel();
      if (await lock.exists() && await lock.readAsString() == token) {
        await lock.delete();
      }
    }
  }

  Future<void> _refreshOperationLock(File lock, String token) async {
    try {
      if (await lock.exists() && await lock.readAsString() == token) {
        await lock.setLastModified(DateTime.now());
      }
    } catch (error, stackTrace) {
      developer.log(
        'Could not refresh the backup-operation lock.',
        name: 'alacena.backup',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}

Future<Directory> _defaultPhotoDirectory() async {
  final documents = await getApplicationDocumentsDirectory();
  return Directory(p.join(documents.path, 'photos'));
}
