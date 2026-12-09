import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:developer' as developer;
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../domain/models.dart';

class AppDatabase {
  factory AppDatabase({
    Database? testDatabase,
    DatabaseFactory? databaseFactoryOverride,
    String? databasePathOverride,
  }) {
    if (testDatabase == null &&
        databaseFactoryOverride == null &&
        databasePathOverride == null) {
      return _shared;
    }
    return AppDatabase._(
      testDatabase,
      databaseFactoryOverride,
      databasePathOverride,
      true,
    );
  }
  factory AppDatabase.background() => AppDatabase._(null, null, null, true);
  AppDatabase._(
    this.testDatabase,
    this._databaseFactoryOverride,
    this._databaseFilePath,
    this._allowClose,
  );
  static final AppDatabase _shared = AppDatabase._(null, null, null, false);
  final Database? testDatabase;
  final DatabaseFactory? _databaseFactoryOverride;
  final bool _allowClose;
  final _AsyncMutex _operations = _AsyncMutex();
  Database? _database;
  Future<Database>? _openingDatabase;
  Future<void>? _seedingFuture;
  bool _seededThisSession = false;
  String? _databaseFilePath;
  DatabaseFactory get _databaseFactory =>
      _databaseFactoryOverride ?? databaseFactory;
  static const schemaVersion = 9;
  static const _uuid = Uuid();
  Future<Database> get database async {
    final testDb = testDatabase;
    if (testDb != null) return testDb;
    final currentDatabase = _database;
    if (currentDatabase != null && currentDatabase.isOpen) {
      return currentDatabase;
    }
    if (currentDatabase != null) {
      developer.log(
        'Reopening a closed Alacena SQLite connection.',
        name: 'alacena.database',
      );
      _database = null;
    }
    final openingDatabase = _openingDatabase;
    if (openingDatabase != null) return openingDatabase;
    final opening = _openDatabase();
    _openingDatabase = opening;
    try {
      return await opening;
    } finally {
      if (identical(_openingDatabase, opening)) _openingDatabase = null;
    }
  }

  Future<Database> _openDatabase() async {
    final path =
        _databaseFilePath ??
        p.join((await getApplicationDocumentsDirectory()).path, 'alacena.db');
    _databaseFilePath = path;
    final openedDatabase = await _databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        singleInstance: false,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
          await db.rawQuery('PRAGMA journal_mode = WAL');
        },
        onCreate: (db, version) async => createSchema(db),
        onUpgrade: _upgradeSchema,
        onOpen: (db) async => _ensurePerformanceIndexes(db),
      ),
    );
    _database = openedDatabase;
    return openedDatabase;
  }

  static Future<void> _ensurePerformanceIndexes(DatabaseExecutor db) async {
    final tableRows = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    final tables = tableRows.map((r) => r['name'] as String?).whereType<String>().toSet();

    if (tables.contains('pantry_items')) {
      await db.execute(
        'CREATE INDEX IF NOT EXISTS pantry_items_active '
        'ON pantry_items(deleted_at, name)',
      );
    }
    if (tables.contains('shopping_items')) {
      await db.execute(
        'CREATE INDEX IF NOT EXISTS shopping_items_active '
        'ON shopping_items(deleted_at, name)',
      );
    }
    if (tables.contains('dish_ingredients')) {
      await db.execute(
        'CREATE INDEX IF NOT EXISTS dish_ingredients_dish '
        'ON dish_ingredients(dish_id, position)',
      );
      await db.execute(
        'CREATE INDEX IF NOT EXISTS dish_ingredients_dish_active '
        'ON dish_ingredients(dish_id, deleted_at, position)',
      );
    }
    if (tables.contains('ingredient_aliases')) {
      await db.execute(
        'CREATE INDEX IF NOT EXISTS ingredient_aliases_active '
        'ON ingredient_aliases(deleted_at, ingredient_id)',
      );
    }
    if (tables.contains('purchase_history')) {
      await db.execute(
        'CREATE INDEX IF NOT EXISTS purchase_history_active '
        'ON purchase_history(deleted_at, purchased_at DESC)',
      );
    }
    if (tables.contains('dishes')) {
      await db.execute(
        'CREATE INDEX IF NOT EXISTS dishes_source_active '
        'ON dishes(source, deleted_at, name COLLATE NOCASE)',
      );
    }
    if (tables.contains('ingredients')) {
      await db.execute(
        'CREATE INDEX IF NOT EXISTS ingredients_source_name '
        'ON ingredients(source, name COLLATE NOCASE)',
      );
    }
  }

  Future<T> withDatabase<T>(Future<T> Function(Database db) operation) =>
      _operations.synchronized(() async {
        var db = await database;
        if (!db.isOpen) {
          _database = null;
          db = await database;
        }
        try {
          return await operation(db);
        } catch (error) {
          if (!_isClosedDatabaseError(error)) rethrow;
          developer.log(
            'SQLite reported a closed connection; reopening and retrying once.',
            name: 'alacena.database',
            error: error,
          );
          if (identical(_database, db)) _database = null;
          db = await database;
          return operation(db);
        }
      });
  Future<T> withMaintenance<T>(Future<T> Function() operation) =>
      _operations.synchronized(operation);
  static bool _isClosedDatabaseError(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('database_closed') ||
        message.contains('database is closed');
  }

  static Future<void> createSchema(DatabaseExecutor db) async {
    const audit =
        'created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT';
    await db.execute('''
      CREATE TABLE ingredients (
        id TEXT PRIMARY KEY, name TEXT NOT NULL UNIQUE, category TEXT NOT NULL,
        source TEXT NOT NULL DEFAULT 'seed' CHECK (source IN ('seed', 'user')),
        default_unit TEXT NOT NULL DEFAULT 'unidad',
        translations_json TEXT NOT NULL DEFAULT '{}',
        image_asset TEXT,
        $audit
      )
    ''');
    await db.execute('''
      CREATE TABLE ingredient_aliases (
        id TEXT PRIMARY KEY, ingredient_id TEXT NOT NULL, alias TEXT NOT NULL,
        $audit, FOREIGN KEY (ingredient_id) REFERENCES ingredients(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE pantry_items (
        id TEXT PRIMARY KEY, ingredient_id TEXT, name TEXT NOT NULL,
        category TEXT NOT NULL DEFAULT 'otros',
        quantity REAL CHECK (quantity IS NULL OR quantity BETWEEN 0 AND 100000),
        unit TEXT CHECK (unit IS NULL OR unit IN
          ('unidad', 'g', 'kg', 'ml', 'l', 'taza', 'cda', 'cdta', 'paquete', 'lata', 'docena')),
        location TEXT, expires_at TEXT, photo_path TEXT, note TEXT,
        is_assumed INTEGER NOT NULL DEFAULT 0,
        $audit, FOREIGN KEY (ingredient_id) REFERENCES ingredients(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE shopping_items (
        id TEXT PRIMARY KEY, ingredient_id TEXT, name TEXT NOT NULL,
        quantity REAL CHECK (quantity IS NULL OR quantity BETWEEN 0 AND 100000),
        unit TEXT CHECK (unit IS NULL OR unit IN
          ('unidad', 'g', 'kg', 'ml', 'l', 'taza', 'cda', 'cdta', 'paquete', 'lata', 'docena')),
        photo_path TEXT, note TEXT,
        $audit, FOREIGN KEY (ingredient_id) REFERENCES ingredients(id)
      )
    ''');
    await _createPurchaseHistoryTable(db);
    await db.execute('''
      CREATE TABLE dishes (
        id TEXT PRIMARY KEY, name TEXT NOT NULL, meal TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '', image TEXT, steps_json TEXT NOT NULL DEFAULT '[]',
        translations_json TEXT NOT NULL DEFAULT '{}',
        source TEXT NOT NULL DEFAULT 'seed',
        category TEXT, image_source TEXT, image_url TEXT,
        image_asset TEXT, photo_path TEXT, meal_types TEXT NOT NULL DEFAULT '["cualquier"]',
        servings INTEGER, prep_minutes INTEGER, cook_minutes INTEGER, difficulty TEXT,
        note TEXT, is_favorite INTEGER NOT NULL DEFAULT 0,
        $audit
      )
    ''');
    await db.execute('''
      CREATE TABLE dish_ingredients (
        id TEXT PRIMARY KEY, dish_id TEXT NOT NULL, ingredient_id TEXT NOT NULL,
        amount REAL, unit TEXT, optional INTEGER NOT NULL DEFAULT 0,
        base_amount REAL, base_unit TEXT,
        at_taste INTEGER NOT NULL DEFAULT 0, note TEXT, display_name TEXT,
        position INTEGER NOT NULL,
        $audit, FOREIGN KEY (dish_id) REFERENCES dishes(id),
        FOREIGN KEY (ingredient_id) REFERENCES ingredients(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE assumed_basics (
        id TEXT PRIMARY KEY, ingredient_id TEXT NOT NULL UNIQUE, enabled INTEGER NOT NULL DEFAULT 1,
        $audit, FOREIGN KEY (ingredient_id) REFERENCES ingredients(id)
      )
    ''');
    await _ensurePerformanceIndexes(db);
    await _createNotificationEventsTable(db);
    await _createInventoryValidationTriggers(db);
  }

  static Future<void> _upgradeSchema(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 1) {
      await createSchema(db);
      return;
    }
    if (oldVersion < 2) await _createNotificationEventsTable(db);
    if (oldVersion < 3) await _createInventoryValidationTriggers(db);
    if (oldVersion < 4) await _addItemNotes(db);
    if (oldVersion < 5) await _createPurchaseHistoryTable(db);
    if (oldVersion < 6) await _upgradeRecipesSchema(db);
    if (oldVersion < 7) await _upgradeDishCatalogSchema(db);
    if (oldVersion < 8) await _upgradeIngredientImageSchema(db);
    if (oldVersion < 9) await _recreateInventoryValidationTriggers(db);
  }

  static Future<void> _upgradeDishCatalogSchema(DatabaseExecutor db) async {
    if (!await _tableExists(db, 'dishes')) return;
    final sqlRows = await db.rawQuery(
      "SELECT sql FROM sqlite_master WHERE type='table' AND name='dishes'",
    );
    final sql =
        (sqlRows.isNotEmpty ? sqlRows.first['sql'] as String? : null) ?? '';
    final needsRebuild = sql.contains("CHECK (source IN ('seed', 'user'))");
    if (needsRebuild) {
      await db.execute('ALTER TABLE dishes RENAME TO dishes_old_v7');
      await db.execute('''
        CREATE TABLE dishes (
          id TEXT PRIMARY KEY, name TEXT NOT NULL, meal TEXT NOT NULL,
          description TEXT NOT NULL DEFAULT '', image TEXT, steps_json TEXT NOT NULL DEFAULT '[]',
          translations_json TEXT NOT NULL DEFAULT '{}',
          source TEXT NOT NULL DEFAULT 'seed',
          category TEXT, image_source TEXT, image_url TEXT,
          image_asset TEXT, photo_path TEXT, meal_types TEXT NOT NULL DEFAULT '["cualquier"]',
          servings INTEGER, prep_minutes INTEGER, cook_minutes INTEGER, difficulty TEXT,
          note TEXT, is_favorite INTEGER NOT NULL DEFAULT 0,
          created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT
        )
      ''');
      await db.execute('''
        INSERT INTO dishes (id,name,meal,description,image,steps_json,translations_json,source,category,image_source,image_url,image_asset,photo_path,meal_types,servings,prep_minutes,cook_minutes,difficulty,note,is_favorite,created_at,updated_at,deleted_at)
        SELECT id,name,meal,description,image,steps_json,translations_json,source,NULL,NULL,NULL,image_asset,photo_path,meal_types,servings,prep_minutes,cook_minutes,difficulty,note,is_favorite,created_at,updated_at,deleted_at
        FROM dishes_old_v7
      ''');
      await db.execute('DROP TABLE dishes_old_v7');
      await db.execute(
        "CREATE INDEX IF NOT EXISTS dishes_source_active ON dishes(source, deleted_at, name COLLATE NOCASE)",
      );
    } else {
      await _addColumns(db, 'dishes', {
        'category': 'TEXT',
        'image_source': 'TEXT',
        'image_url': 'TEXT',
      });
    }
  }

  static Future<void> _upgradeIngredientImageSchema(DatabaseExecutor db) async {
    if (!await _tableExists(db, 'ingredients')) return;
    await _addColumns(db, 'ingredients', {'image_asset': 'TEXT'});
  }

  static Future<void> _upgradeRecipesSchema(DatabaseExecutor db) async {
    if (await _tableExists(db, 'ingredients')) {
      await _addColumns(db, 'ingredients', {
        'source': "TEXT NOT NULL DEFAULT 'seed'",
        'default_unit': "TEXT NOT NULL DEFAULT 'unidad'",
        'translations_json': "TEXT NOT NULL DEFAULT '{}'",
      });
      await db.execute(
        "CREATE INDEX IF NOT EXISTS ingredients_source_name "
        "ON ingredients(source, name COLLATE NOCASE)",
      );
    }
    if (await _tableExists(db, 'dishes')) {
      await _addColumns(db, 'dishes', {
        'source': "TEXT NOT NULL DEFAULT 'seed'",
        'image_asset': 'TEXT',
        'photo_path': 'TEXT',
        'meal_types': """TEXT NOT NULL DEFAULT '["cualquier"]'""",
        'servings': 'INTEGER',
        'prep_minutes': 'INTEGER',
        'cook_minutes': 'INTEGER',
        'difficulty': 'TEXT',
        'note': 'TEXT',
        'is_favorite': 'INTEGER NOT NULL DEFAULT 0',
      });
      await db.execute(
        "UPDATE dishes SET image_asset = image WHERE image IS NOT NULL AND "
        "image_asset IS NULL",
      );
      await db.execute(
        "CREATE INDEX IF NOT EXISTS dishes_source_active "
        "ON dishes(source, deleted_at, name COLLATE NOCASE)",
      );
    }
    if (await _tableExists(db, 'dish_ingredients')) {
      await _addColumns(db, 'dish_ingredients', {
        'base_amount': 'REAL',
        'base_unit': 'TEXT',
        'at_taste': 'INTEGER NOT NULL DEFAULT 0',
        'note': 'TEXT',
        'display_name': 'TEXT',
      });
    }
  }

  static Future<bool> _tableExists(DatabaseExecutor db, String table) async {
    final rows = await db.rawQuery(
      "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
      [table],
    );
    return rows.isNotEmpty;
  }

  static Future<void> _addColumns(
    DatabaseExecutor db,
    String table,
    Map<String, String> definitions,
  ) async {
    final columns = await db.rawQuery('PRAGMA table_info("$table")');
    final existing = columns.map((row) => row['name'] as String).toSet();
    for (final entry in definitions.entries) {
      if (existing.contains(entry.key)) continue;
      await db.execute(
        'ALTER TABLE "$table" ADD COLUMN "${entry.key}" ${entry.value}',
      );
    }
  }

  static Future<void> _createPurchaseHistoryTable(DatabaseExecutor db) async {
    final existingTables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name = 'purchase_history'",
    );
    if (existingTables.isNotEmpty) return;
    await db.execute('''
      CREATE TABLE purchase_history (
        id TEXT PRIMARY KEY, product TEXT NOT NULL, quantity REAL NOT NULL,
        unit TEXT NOT NULL, presentation TEXT, category TEXT NOT NULL,
        note TEXT, purchased_at TEXT NOT NULL,
        price_cents INTEGER CHECK (price_cents IS NULL OR price_cents >= 0),
        currency TEXT NOT NULL DEFAULT 'DOP',
        shopping_item_id TEXT NOT NULL, pantry_item_id TEXT NOT NULL,
        pantry_created INTEGER NOT NULL CHECK (pantry_created IN (0, 1)),
        quantity_added REAL NOT NULL CHECK (quantity_added > 0),
        pantry_updated_at TEXT NOT NULL,
        created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT,
        FOREIGN KEY (shopping_item_id) REFERENCES shopping_items(id),
        FOREIGN KEY (pantry_item_id) REFERENCES pantry_items(id)
      )
    ''');
    await db.execute(
      'CREATE INDEX purchase_history_active ON '
      'purchase_history(deleted_at, purchased_at DESC)',
    );
  }

  static Future<void> _addItemNotes(DatabaseExecutor db) async {
    for (final table in ['pantry_items', 'shopping_items']) {
      final columns = await db.rawQuery('PRAGMA table_info("$table")');
      if (columns.any((column) => column['name'] == 'note')) continue;
      await db.execute('ALTER TABLE "$table" ADD COLUMN note TEXT');
    }
  }

  static Future<void> _recreateInventoryValidationTriggers(
    DatabaseExecutor db,
  ) async {
    for (final table in ['pantry_items', 'shopping_items']) {
      await db.execute('DROP TRIGGER IF EXISTS ${table}_validate_insert');
      await db.execute('DROP TRIGGER IF EXISTS ${table}_validate_update');
    }
    await _createInventoryValidationTriggers(db);
  }

  static Future<void> _createInventoryValidationTriggers(
    DatabaseExecutor db,
  ) async {
    String invalidActiveItem({required bool allowZeroQuantity}) {
      final minQuantityCheck = allowZeroQuantity
          ? 'NEW.quantity < 0'
          : 'NEW.quantity <= 0';
      return '''
      NEW.deleted_at IS NULL AND (
        length(trim(NEW.name)) < 2 OR length(trim(NEW.name)) > 60 OR
        NEW.quantity IS NULL OR $minQuantityCheck OR NEW.quantity > 100000 OR
        NEW.unit IS NULL OR NEW.unit NOT IN
          ('unidad', 'g', 'kg', 'ml', 'l', 'taza', 'cda', 'cdta', 'paquete', 'lata', 'docena') OR
        round(NEW.quantity, 3) != NEW.quantity OR
        (NEW.unit IN ('unidad', 'paquete', 'lata', 'docena') AND
          NEW.quantity != CAST(NEW.quantity AS INTEGER))
      )
    ''';
    }

    for (final spec in [
      ('pantry_items', true),
      ('shopping_items', false),
    ]) {
      final table = spec.$1;
      if (!await _tableExists(db, table)) continue;
      final condition = invalidActiveItem(allowZeroQuantity: spec.$2);
      await db.execute('''
        CREATE TRIGGER IF NOT EXISTS ${table}_validate_insert
        BEFORE INSERT ON $table
        WHEN $condition
        BEGIN
          SELECT RAISE(ABORT, 'input validation failed');
        END
      ''');
      await db.execute('''
        CREATE TRIGGER IF NOT EXISTS ${table}_validate_update
        BEFORE UPDATE ON $table
        WHEN $condition
        BEGIN
          SELECT RAISE(ABORT, 'input validation failed');
        END
      ''');
    }
  }

  static Future<void> _createNotificationEventsTable(
    DatabaseExecutor db,
  ) async {
    await db.execute('''
      CREATE TABLE notification_events (
        id TEXT PRIMARY KEY, event_type TEXT NOT NULL, affected_at TEXT NOT NULL,
        retention_limit INTEGER NOT NULL,
        created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT
      )
    ''');
    await db.execute(
      'CREATE INDEX notification_events_active ON '
      'notification_events(deleted_at, created_at)',
    );
  }

  /// Ensures seed data is synchronized once per database session, coalescing
  /// concurrent callers so startup/providers never trigger duplicate syncs.
  Future<void> ensureSeeded() {
    if (_seededThisSession) return Future<void>.value();
    final pending = _seedingFuture;
    if (pending != null) return pending;
    final run = seedIfNeeded();
    _seedingFuture = run;
    return run.whenComplete(() {
      if (identical(_seedingFuture, run)) {
        _seedingFuture = null;
      }
    });
  }

  /// Invalidates the in-memory seed cache (e.g., after restoring a backup).
  void invalidateSeedCache() {
    _seededThisSession = false;
  }

  Future<void> seedIfNeeded() => withDatabase((db) async {
    final source = await rootBundle.loadString('assets/data/dishes.json');
    final rows = (jsonDecode(source) as List<Object?>)
        .cast<Map<String, Object?>>();
    final now = DateTime.now().toUtc().toIso8601String();
    await db.transaction((txn) async {
      final existingIngRows = await txn.query(
        'ingredients',
        columns: ['id', 'name', 'source', 'translations_json', 'image_asset'],
      );
      final existingIngredientsByName = <String, Map<String, Object?>>{
        for (final r in existingIngRows) r['name']! as String: r,
      };
      final existingIngredientsByLower = <String, Map<String, Object?>>{
        for (final r in existingIngRows)
          (r['name']! as String).trim().toLowerCase(): r,
      };
      final existingDishRows = await txn.query('dishes');
      final existingDishesById = <String, Map<String, Object?>>{
        for (final r in existingDishRows) r['id']! as String: r,
      };

      final ingredientIds = <String, String>{};
      final names = <String>{
        'sal',
        'aceite',
        'ajo',
        'cebolla',
        'agua',
        'pimienta',
      };
      for (final row in rows) {
        final spanish =
            (row['content']! as Map<String, Object?>)['es']!
                as Map<String, Object?>;
        for (final raw in spanish['ingredients']! as List<Object?>) {
          final name = (raw as Map<String, Object?>)['name']! as String;
          if (_isPlaceholderIngredient(name)) continue;
          names.add(name);
        }
      }
      for (final food in _seedFoodCatalog) {
        names.add(food['name']!);
      }
      final foodCatalogI18n = await _loadFoodCatalogI18n();
      final ingredientTranslations = <String, Map<String, String>>{};
      for (final row in rows) {
        final content = row['content']! as Map<String, Object?>;
        final spanish = content['es']! as Map<String, Object?>;
        final spanishIngredients = spanish['ingredients']! as List<Object?>;
        for (final localeEntry in content.entries) {
          final localeContent = localeEntry.value! as Map<String, Object?>;
          final translatedIngredients =
              localeContent['ingredients']! as List<Object?>;
          final translationCount = translatedIngredients.length;
          for (
            var index = 0;
            index < spanishIngredients.length && index < translationCount;
            index++
          ) {
            final name =
                (spanishIngredients[index]! as Map<String, Object?>)['name']!
                    as String;
            final translated =
                (translatedIngredients[index]! as Map<String, Object?>)['name']!
                    as String;
            if (translated.trim().toLowerCase() ==
                name.trim().toLowerCase()) {
              continue;
            }
            ingredientTranslations.putIfAbsent(
              name,
              () => {},
            )[localeEntry.key] = translated;
          }
        }
      }
      for (final name in names) {
        final canonicalName = _titleCaseFoodName(name);
        if (canonicalName.isEmpty) continue;
        final id = _stableId('ingredient:$canonicalName');
        final catalogTranslations = _lookupFoodI18n(foodCatalogI18n, [
          name,
          canonicalName,
        ]);
        final providedTranslations =
            ingredientTranslations[name] ?? const <String, String>{};
        final translations = <String, String>{
          'es': canonicalName,
          ...providedTranslations,
          ...catalogTranslations,
          // The built-in dictionary is authoritative for English so a recipe
          // that repeats Spanish food names cannot erase searchable synonyms.
          'en':
              _englishIngredientNames[name] ??
              _englishIngredientNames[canonicalName] ??
              catalogTranslations['en'] ??
              providedTranslations['en'] ??
              canonicalName,
        };
        final encodedTranslations = jsonEncode(translations);
        final foodMeta = _seedFoodMeta(canonicalName);
        final imageAsset =
            _seedIngredientImageAsset(canonicalName) ?? foodMeta?['image'];
        final existingRow =
            existingIngredientsByName[canonicalName] ??
            existingIngredientsByLower[canonicalName.toLowerCase()];
        if (existingRow == null) {
          await txn.insert('ingredients', {
            'id': id,
            'name': canonicalName,
            'category': foodMeta?['category'] ?? _categoryFor(canonicalName),
            'source': 'seed',
            'default_unit': foodMeta?['default_unit'] ?? 'unidad',
            'translations_json': encodedTranslations,
            'image_asset': imageAsset,
            'created_at': now,
            'updated_at': now,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
          ingredientIds[name] = id;
        } else {
          ingredientIds[name] = existingRow['id']! as String;
          if (existingRow['source'] == 'seed') {
            final updates = <String, Object?>{};
            if (existingRow['translations_json'] != encodedTranslations) {
              updates['translations_json'] = encodedTranslations;
            }
            if (existingRow['image_asset'] != imageAsset) {
              updates['image_asset'] = imageAsset;
            }
            final meta = _seedFoodMeta(canonicalName);
            if (meta != null) {
              final metaCategory = meta['category'];
              final metaUnit = meta['default_unit'];
              if (metaCategory != null && metaCategory.isNotEmpty) {
                updates['category'] = metaCategory;
              }
              if (metaUnit != null && metaUnit.isNotEmpty) {
                updates['default_unit'] = metaUnit;
              }
            }
            if (updates.isNotEmpty) {
              updates['updated_at'] = now;
              await txn.update(
                'ingredients',
                updates,
                where: 'id = ? AND source = ?',
                whereArgs: [existingRow['id'], 'seed'],
              );
            }
          }
        }
      }
      const aliases = <String, String>{
        'calabaza': 'auyama',
        'zapallo': 'auyama',
        'ají gustoso': 'ají cubanela',
        'aji gustoso': 'ají cubanela',
        'cilantro ancho': 'cilantro',
        'jelly': 'jalea',
      };
      for (final entry in aliases.entries) {
        final canonical = _findCanonical(names, entry.value);
        if (canonical == null) continue;
        await txn.insert('ingredient_aliases', {
          'id': _stableId('alias:${entry.key}'),
          'ingredient_id': ingredientIds[canonical],
          'alias': entry.key,
          'created_at': now,
          'updated_at': now,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      // Backfill image assets for existing ingredients (including user/legacy) by name match.
      final allIngredients = await txn.query(
        'ingredients',
        columns: ['id', 'name', 'image_asset'],
        where: 'deleted_at IS NULL',
      );
      for (final ing in allIngredients) {
        final current = ing['image_asset'] as String?;
        if (current != null && current.isNotEmpty) continue;
        final resolved = _seedIngredientImageAsset(
          ing['name'] as String? ?? '',
        );
        if (resolved == null || resolved.isEmpty) continue;
        await txn.update(
          'ingredients',
          {'image_asset': resolved, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [ing['id']],
        );
      }
      for (final row in rows) {
        final dish = Dish.fromJson(row);
        final dishValues = {
          'name': dish.name,
          'meal': dish.meal,
          'description': dish.description,
          'image': dish.image,
          'image_asset': dish.image,
          'source': (row['source'] as String?) ?? 'seed',
          'category': row['category'] as String?,
          'image_source': row['imageSource'] as String?,
          'image_url': row['imageUrl'] as String?,
          'meal_types': jsonEncode(dish.mealTypes),
          'steps_json': jsonEncode(dish.steps),
          'translations_json': jsonEncode(dish.content),
          'updated_at': now,
          'deleted_at': null,
        };
        final existingDishRow = existingDishesById[dish.id];
        final seedSource = (row['source'] as String?) ?? 'seed';
        if (existingDishRow != null) {
          final existingSource =
              (existingDishRow['source'] as String?) ?? 'seed';
          if (existingSource == 'user') continue;
          // allow updating legacy seed rows with new source-tagged catalog rows
          if (existingSource != seedSource && existingSource != 'seed') {
            continue;
          }
        }
        final dishChanged =
            existingDishRow == null ||
            dishValues.entries.any(
              (entry) => existingDishRow[entry.key] != entry.value,
            );
        if (existingDishRow == null) {
          await txn.insert('dishes', {
            'id': dish.id,
            ...dishValues,
            'created_at': now,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
        } else if (dishChanged) {
          await txn.update(
            'dishes',
            dishValues,
            where: 'id = ? AND source != ?',
            whereArgs: [dish.id, 'user'],
          );
        }
        if (!dishChanged) continue;
        await txn.update(
          'dish_ingredients',
          {'deleted_at': now, 'updated_at': now},
          where: 'dish_id = ? AND deleted_at IS NULL',
          whereArgs: [dish.id],
        );
        for (var index = 0; index < dish.ingredients.length; index++) {
          final ingredient = dish.ingredients[index];
          final ingredientId = ingredientIds[ingredient.name];
          if (ingredientId == null) continue;
          final relationId = _stableId('dish:${dish.id}:ingredient:$index');
          final relationValues = {
            'dish_id': dish.id,
            'ingredient_id': ingredientId,
            'amount': ingredient.amount,
            'unit': ingredient.unit,
            'base_amount': ingredient.baseAmount,
            'base_unit': ingredient.baseUnit,
            'optional': ingredient.optional ? 1 : 0,
            'at_taste': 0,
            'display_name': null,
            'position': index,
            'updated_at': now,
            'deleted_at': null,
          };
          await txn.insert('dish_ingredients', {
            'id': relationId,
            ...relationValues,
            'created_at': now,
          }, conflictAlgorithm: ConflictAlgorithm.ignore);
          await txn.update(
            'dish_ingredients',
            relationValues,
            where: 'id = ? AND dish_id = ?',
            whereArgs: [relationId, dish.id],
          );
        }
      }
      for (final id in _retiredSeedDishIds) {
        await txn.update(
          'dishes',
          {'deleted_at': now, 'updated_at': now},
          where: 'id = ? AND source != ?',
          whereArgs: [id, 'user'],
        );
      }
      for (final name in names) {
        await txn.insert('assumed_basics', {
          'id': _stableId('basic:$name'),
          'ingredient_id': ingredientIds[name],
          'enabled': ['sal', 'aceite', 'ajo'].contains(name) ? 1 : 0,
          'created_at': now,
          'updated_at': now,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    });
    await syncFoodAssets(db);
    _seededThisSession = true;
  });
  static String _stableId(String value) =>
      _uuid.v5(Namespace.url.value, 'alacena:$value');
  static String? _findCanonical(Set<String> names, String name) {
    for (final candidate in names) {
      if (candidate.toLowerCase() == name.toLowerCase()) return candidate;
    }
    return null;
  }

  static const _englishIngredientNames = <String, String>{
    'aceite': 'oil',
    'agua': 'water',
    'aguacate': 'avocado',
    'ajo': 'garlic',
    'ají cubanela': 'cubanelle pepper',
    'arenque': 'herring',
    'arroz': 'rice',
    'auyama': 'pumpkin',
    'avena': 'oats',
    'azúcar': 'sugar',
    'batata': 'sweet potato',
    'berenjena': 'eggplant',
    'camarones': 'shrimp',
    'canela': 'cinnamon',
    'cebolla': 'onion',
    'cebolla roja': 'red onion',
    'cerdo': 'pork',
    'chivo': 'goat',
    'cilantro': 'cilantro',
    'clavo dulce': 'whole cloves',
    'guandules': 'pigeon peas',
    'habas': 'fava beans',
    'habichuelas negras': 'black beans',
    'habichuelas rojas': 'red beans',
    'harina de maíz': 'cornmeal',
    'harina de trigo': 'wheat flour',
    'hielo': 'ice',
    'huevos': 'eggs',
    'jalea': 'jelly',
    'jugo de naranja': 'orange juice',
    'kétchup': 'ketchup',
    'leche': 'milk',
    'leche de coco': 'coconut milk',
    'leche evaporada': 'evaporated milk',
    'limón': 'lime',
    'longaniza': 'Dominican sausage',
    'mantequilla': 'butter',
    'mayonesa': 'mayonnaise',
    'maíz': 'corn',
    'molleja de pollo': 'chicken gizzards',
    'nuez moscada': 'nutmeg',
    'orégano': 'oregano',
    'pan de agua': 'Dominican water bread',
    'pasas': 'raisins',
    'pescado': 'fish',
    'plátanos maduros': 'ripe plantains',
    'plátanos verdes': 'green plantains',
    'pollo': 'chicken',
    'queso': 'cheese',
    'queso de freír': 'frying cheese',
    'repollo': 'cabbage',
    'res': 'beef',
    'res molida': 'ground beef',
    'sal': 'salt',
    'salchichas': 'sausages',
    'salami': 'salami',
    'sardinas': 'sardines',
    'tomate': 'tomato',
    'trigo': 'wheat',
    'vainilla': 'vanilla',
    'yuca': 'cassava',
    'zanahoria': 'carrot',
  };
  static const List<Map<String, String>> _seedFoodCatalog = [
    {
      'name': '7 Up',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Refrescos',
      'type': 'bebida',
      'image': 'assets/food/beverages/sodas/beverage-seven-up.webp',
    },
    {
      'name': '911',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Refrescos',
      'type': 'bebida',
      'image': 'assets/food/beverages/sodas/beverage-911.webp',
    },
    {
      'name': 'Aceite de oliva',
      'category': 'condimentos',
      'default_unit': 'ml',
      'subcategory': 'Aceites',
      'type': 'despensa',
      'image': 'assets/food/condiments/oils/condiment-olive-oil.webp',
    },
    {
      'name': 'Aceite vegetal',
      'category': 'condimentos',
      'default_unit': 'ml',
      'subcategory': 'Aceites',
      'type': 'despensa',
      'image': 'assets/food/condiments/oils/condiment-vegetable-oil.png',
    },
    {
      'name': 'Aderezo',
      'category': 'condimentos',
      'default_unit': 'ml',
      'subcategory': 'Aderezos',
      'type': 'despensa',
      'image': 'assets/food/condiments/dressings/condiment-dressing.webp',
    },
    {
      'name': 'Agua',
      'category': 'bebidas',
      'default_unit': 'ml',
      'subcategory': 'Agua',
      'type': 'bebida',
      'image': 'assets/food/beverages/water/beverage-water.jpeg',
    },
    {
      'name': 'Aguacate',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Frutas tropicales',
      'type': 'fresco',
      'image': 'assets/food/fruits/tropical/fruit-avocado.jpg',
    },
    {
      'name': 'Ají cubanela',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Ajíes',
      'type': 'fresco',
      'image': 'assets/food/vegetables/peppers/vegetable-cubanela-pepper.jpeg',
    },
    {
      'name': 'Ají rojo',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Ajíes',
      'type': 'fresco',
      'image': 'assets/food/vegetables/peppers/vegetable-red-pepper.jpeg',
    },
    {
      'name': 'Apio',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Verduras',
      'type': 'fresco',
      'image': 'assets/food/vegetables/stems/vegetable-celery.webp',
    },
    {
      'name': 'Arenque',
      'category': 'carnes',
      'default_unit': 'lb',
      'subcategory': 'Pescados y mariscos',
      'type': 'proteina',
      'image': 'assets/food/meats/fish-seafood/meat-herring.jpeg',
    },
    {
      'name': 'Arroz blanco',
      'category': 'granos',
      'default_unit': 'lb',
      'subcategory': 'Arroces',
      'type': 'despensa',
      'image': 'assets/food/grains/rice/grain-white-rice.jpeg',
    },
    {
      'name': 'Atún',
      'category': 'granos',
      'default_unit': 'lata',
      'subcategory': 'Enlatados',
      'type': 'despensa',
      'image': 'assets/food/canned/fish/canned-tuna.webp',
    },
    {
      'name': 'Auyama',
      'category': 'víveres',
      'default_unit': 'lb',
      'subcategory': 'Vegetales',
      'type': 'fresco',
      'image': 'assets/food/vegetables/squash/vegetable-pumpkin.jpeg',
    },
    {
      'name': 'Avena (Oatmeal)',
      'category': 'granos',
      'default_unit': 'g',
      'subcategory': 'Cereales',
      'type': 'despensa',
      'image': 'assets/food/grains/cereals/grain-oats.jpg',
    },
    {
      'name': 'Azúcar',
      'category': 'condimentos',
      'default_unit': 'lb',
      'subcategory': 'Endulzantes',
      'type': 'despensa',
      'image': 'assets/food/condiments/sweeteners/condiment-sugar.webp',
    },
    {
      'name': 'Bacalao',
      'category': 'carnes',
      'default_unit': 'lb',
      'subcategory': 'Pescados y mariscos',
      'type': 'proteina',
      'image': 'assets/food/meats/fish-seafood/meat-codfish.webp',
    },
    {
      'name': 'Batata',
      'category': 'víveres',
      'default_unit': 'lb',
      'subcategory': 'Tubérculos',
      'type': 'fresco',
      'image': 'assets/food/vegetables/roots/vegetable-sweet-potato.jpeg',
    },
    {
      'name': 'Bizcocho',
      'category': 'granos',
      'default_unit': 'unidad',
      'subcategory': 'Repostería',
      'type': 'panaderia',
      'image': 'assets/food/bakery/cakes/bakery-cake.webp',
    },
    {
      'name': 'Canela',
      'category': 'especias',
      'default_unit': 'g',
      'subcategory': 'Especias',
      'type': 'despensa',
      'image': 'assets/food/spices/ground-spices/spice-cinnamon.webp',
    },
    {
      'name': 'Cebolla',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Vegetales',
      'type': 'fresco',
      'image': 'assets/food/vegetables/bulbs/vegetable-onion.png',
    },
    {
      'name': 'Cebolla roja',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Vegetales',
      'type': 'fresco',
      'image': 'assets/food/vegetables/bulbs/vegetable-red-onion.webp',
    },
    {
      'name': 'Cerdo',
      'category': 'carnes',
      'default_unit': 'lb',
      'subcategory': 'Carnes',
      'type': 'proteina',
      'image': 'assets/food/meats/pork/meat-pork.webp',
    },
    {
      'name': 'Cerveza Brahma',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Cervezas',
      'type': 'bebida',
      'image': 'assets/food/beverages/beer/beverage-brahma-beer.webp',
    },
    {
      'name': 'Cerveza One',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Cervezas',
      'type': 'bebida',
      'image': 'assets/food/beverages/beer/beverage-one-beer.png',
    },
    {
      'name': 'Cerveza Presidente',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Cervezas',
      'type': 'bebida',
      'image': 'assets/food/beverages/beer/beverage-presidente-beer.webp',
    },
    {
      'name': 'Cheetos',
      'category': 'otros',
      'default_unit': 'unidad',
      'subcategory': 'Snacks',
      'type': 'snack',
      'image': 'assets/food/snacks/chips/snack-cheetos.webp',
    },
    {
      'name': 'Chivo',
      'category': 'carnes',
      'default_unit': 'lb',
      'subcategory': 'Carnes',
      'type': 'proteina',
      'image': 'assets/food/meats/goat/meat-goat.webp',
    },
    {
      'name': 'Choco Rica',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Bebidas lácteas',
      'type': 'bebida',
      'image': 'assets/food/beverages/dairy-drinks/beverage-choco-rica.webp',
    },
    {
      'name': 'Chocolate en tabla',
      'category': 'granos',
      'default_unit': 'unidad',
      'subcategory': 'Repostería',
      'type': 'despensa',
      'image': 'assets/food/bakery/chocolate/bakery-chocolate-bar.webp',
    },
    {
      'name': 'Chuleta de cerdo',
      'category': 'carnes',
      'default_unit': 'lb',
      'subcategory': 'Carnes',
      'type': 'proteina',
      'image': 'assets/food/meats/pork/meat-pork-chop.webp',
    },
    {
      'name': 'Cilantro',
      'category': 'víveres',
      'default_unit': 'paquete',
      'subcategory': 'Hierbas',
      'type': 'fresco',
      'image': 'assets/food/vegetables/herbs/vegetable-cilantro.webp',
    },
    {
      'name': 'Coca-Cola',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Refrescos',
      'type': 'bebida',
      'image': 'assets/food/beverages/sodas/beverage-coca-cola.webp',
    },
    {
      'name': 'Cremola',
      'category': 'granos',
      'default_unit': 'unidad',
      'subcategory': 'Mezclas',
      'type': 'despensa',
      'image': 'assets/food/grains/dessert-mixes/grain-cremola.webp',
    },
    {
      'name': 'Doritos',
      'category': 'otros',
      'default_unit': 'unidad',
      'subcategory': 'Snacks',
      'type': 'snack',
      'image': 'assets/food/snacks/chips/snack-doritos.webp',
    },
    {
      'name': 'Dulce de chocolate',
      'category': 'otros',
      'default_unit': 'unidad',
      'subcategory': 'Dulces',
      'type': 'snack',
      'image': 'assets/food/snacks/candy/snack-chocolate-candy.webp',
    },
    {
      'name': 'Enjuague bucal',
      'category': 'otros',
      'default_unit': 'unidad',
      'subcategory': 'Cuidado personal',
      'type': 'hogar',
      'image': 'assets/food/misc/personal-care/misc-mouthwash.webp',
    },
    {
      'name': 'Ensure',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Bebidas nutricionales',
      'type': 'bebida',
      'image': 'assets/food/beverages/nutritional/beverage-ensure.webp',
    },
    {
      'name': 'Four Loko',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Bebidas alcohólicas',
      'type': 'bebida',
      'image': 'assets/food/beverages/alcoholic/beverage-four-loko.webp',
    },
    {
      'name': 'Fresa',
      'category': 'víveres',
      'default_unit': 'lb',
      'subcategory': 'Frutas',
      'type': 'fresco',
      'image': 'assets/food/fruits/berries/fruit-strawberry-desktop.webp',
    },
    {
      'name': 'Galletas',
      'category': 'otros',
      'default_unit': 'paquete',
      'subcategory': 'Galletas',
      'type': 'snack',
      'image': 'assets/food/snacks/cookies/snack-cookies.webp',
    },
    {
      'name': 'Gatorade',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Bebidas deportivas',
      'type': 'bebida',
      'image': 'assets/food/beverages/sports-drinks/beverage-gatorade.webp',
    },
    {
      'name': 'Gomitas',
      'category': 'otros',
      'default_unit': 'paquete',
      'subcategory': 'Dulces',
      'type': 'snack',
      'image': 'assets/food/snacks/candy/snack-gummy-candy.webp',
    },
    {
      'name': 'Guandules',
      'category': 'granos',
      'default_unit': 'lata',
      'subcategory': 'Legumbres',
      'type': 'despensa',
      'image': 'assets/food/legumes/beans/legume-pigeon-peas.jpeg',
    },
    {
      'name': 'Habichuelas negras',
      'category': 'granos',
      'default_unit': 'lb',
      'subcategory': 'Legumbres',
      'type': 'despensa',
      'image': 'assets/food/legumes/beans/legume-black-beans.webp',
    },
    {
      'name': 'Habichuelas rojas',
      'category': 'granos',
      'default_unit': 'lb',
      'subcategory': 'Legumbres',
      'type': 'despensa',
      'image': 'assets/food/legumes/beans/legume-red-beans.webp',
    },
    {
      'name': 'Harina de maíz',
      'category': 'granos',
      'default_unit': 'lb',
      'subcategory': 'Harinas',
      'type': 'despensa',
      'image': 'assets/food/grains/flours/grain-corn-flour.webp',
    },
    {
      'name': 'Harina de trigo',
      'category': 'granos',
      'default_unit': 'lb',
      'subcategory': 'Harinas',
      'type': 'despensa',
      'image': 'assets/food/grains/flours/grain-wheat-flour.webp',
    },
    {
      'name': 'Hielo',
      'category': 'otros',
      'default_unit': 'paquete',
      'subcategory': 'Congelados',
      'type': 'despensa',
      'image': 'assets/food/misc/frozen/misc-ice.webp',
    },
    {
      'name': 'Hilo dental',
      'category': 'otros',
      'default_unit': 'unidad',
      'subcategory': 'Cuidado personal',
      'type': 'hogar',
      'image': 'assets/food/misc/personal-care/misc-dental-floss.webp',
    },
    {
      'name': 'Hojuelitas',
      'category': 'otros',
      'default_unit': 'unidad',
      'subcategory': 'Snacks',
      'type': 'snack',
      'image': 'assets/food/snacks/chips/snack-chips.webp',
    },
    {
      'name': 'Huevos',
      'category': 'lácteos',
      'default_unit': 'docena',
      'subcategory': 'Huevos',
      'type': 'fresco',
      'image': 'assets/food/dairy/eggs/dairy-eggs.webp',
    },
    {
      'name': 'Jalea',
      'category': 'condimentos',
      'default_unit': 'unidad',
      'subcategory': 'Endulzantes',
      'type': 'despensa',
      'image': 'assets/food/condiments/sweeteners/condiment-jelly.webp',
    },
    {
      'name': 'Jamón',
      'category': 'carnes',
      'default_unit': 'lb',
      'subcategory': 'Embutidos',
      'type': 'proteina',
      'image': 'assets/food/meats/processed/meat-ham.webp',
    },
    {
      'name': 'Jugo de naranja',
      'category': 'bebidas',
      'default_unit': 'l',
      'subcategory': 'Jugos',
      'type': 'bebida',
      'image': 'assets/food/beverages/juices/beverage-orange-juice.webp',
    },
    {
      'name': 'Ketchup',
      'category': 'condimentos',
      'default_unit': 'unidad',
      'subcategory': 'Salsas',
      'type': 'despensa',
      'image': 'assets/food/condiments/sauces/condiment-ketchup.webp',
    },
    {
      'name': 'Kola Real',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Refrescos',
      'type': 'bebida',
      'image': 'assets/food/beverages/sodas/beverage-kola-real.webp',
    },
    {
      'name': 'Lays',
      'category': 'otros',
      'default_unit': 'unidad',
      'subcategory': 'Snacks',
      'type': 'snack',
      'image': 'assets/food/snacks/chips/snack-lays.webp',
    },
    {
      'name': 'Leche',
      'category': 'lácteos',
      'default_unit': 'l',
      'subcategory': 'Lácteos',
      'type': 'fresco',
      'image': 'assets/food/dairy/milk/dairy-milk.webp',
    },
    {
      'name': 'Leche condensada',
      'category': 'lácteos',
      'default_unit': 'lata',
      'subcategory': 'Lácteos',
      'type': 'despensa',
      'image': 'assets/food/dairy/milk/dairy-condensed-milk.webp',
    },
    {
      'name': 'Leche de coco',
      'category': 'lácteos',
      'default_unit': 'lata',
      'subcategory': 'Lácteos',
      'type': 'despensa',
      'image': 'assets/food/dairy/milk/dairy-coconut-milk.webp',
    },
    {
      'name': 'Leche en polvo',
      'category': 'lácteos',
      'default_unit': 'lb',
      'subcategory': 'Lácteos',
      'type': 'despensa',
      'image': 'assets/food/dairy/milk/dairy-powdered-milk.webp',
    },
    {
      'name': 'Leche evaporada',
      'category': 'lácteos',
      'default_unit': 'lata',
      'subcategory': 'Lácteos',
      'type': 'despensa',
      'image': 'assets/food/dairy/milk/dairy-evaporated-milk.webp',
    },
    {
      'name': 'Limón',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Cítricos',
      'type': 'fresco',
      'image': 'assets/food/fruits/citrus/fruit-lime.jpg',
    },
    {
      'name': 'Longaniza',
      'category': 'carnes',
      'default_unit': 'lb',
      'subcategory': 'Embutidos',
      'type': 'proteina',
      'image': 'assets/food/meats/processed/meat-longaniza.webp',
    },
    {
      'name': 'Maíz',
      'category': 'granos',
      'default_unit': 'unidad',
      'subcategory': 'Granos',
      'type': 'despensa',
      'image': 'assets/food/grains/corn/grain-corn.webp',
    },
    {
      'name': 'Malta India',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Maltas',
      'type': 'bebida',
      'image': 'assets/food/beverages/malt/beverage-malta-india.webp',
    },
    {
      'name': 'Malta Morena',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Maltas',
      'type': 'bebida',
      'image': 'assets/food/beverages/malt/beverage-malta-morena.webp',
    },
    {
      'name': 'Malta Tigerbrain',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Maltas',
      'type': 'bebida',
      'image': 'assets/food/beverages/malt/beverage-malta-tigerbrain.webp',
    },
    {
      'name': 'Mandarina',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Cítricos',
      'type': 'fresco',
      'image': 'assets/food/fruits/citrus/fruit-tangerine.webp',
    },
    {
      'name': 'Mantequilla',
      'category': 'lácteos',
      'default_unit': 'lb',
      'subcategory': 'Lácteos',
      'type': 'fresco',
      'image': 'assets/food/dairy/butter/dairy-butter.webp',
    },
    {
      'name': 'Manzana amarilla',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Manzanas',
      'type': 'fresco',
      'image': 'assets/food/fruits/apples/fruit-yellow-apple.webp',
    },
    {
      'name': 'Manzana Fuji',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Manzanas',
      'type': 'fresco',
      'image': 'assets/food/fruits/apples/fruit-fuji-apple.webp',
    },
    {
      'name': 'Manzana Gala',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Manzanas',
      'type': 'fresco',
      'image': 'assets/food/fruits/apples/fruit-gala-apple.webp',
    },
    {
      'name': 'Manzana roja',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Manzanas',
      'type': 'fresco',
      'image': 'assets/food/fruits/apples/fruit-red-apple.webp',
    },
    {
      'name': 'Manzana verde',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Manzanas',
      'type': 'fresco',
      'image': 'assets/food/fruits/apples/fruit-green-apple.webp',
    },
    {
      'name': 'Marshmallow',
      'category': 'otros',
      'default_unit': 'paquete',
      'subcategory': 'Dulces',
      'type': 'snack',
      'image': 'assets/food/snacks/candy/snack-marshmallow.webp',
    },
    {
      'name': 'Mayonesa',
      'category': 'condimentos',
      'default_unit': 'unidad',
      'subcategory': 'Salsas',
      'type': 'despensa',
      'image': 'assets/food/condiments/sauces/condiment-mayonnaise.webp',
    },
    {
      'name': 'Melón',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Frutas',
      'type': 'fresco',
      'image': 'assets/food/fruits/melons/fruit-melon-desktop.webp',
    },
    {
      'name': 'Molondrón',
      'category': 'víveres',
      'default_unit': 'lb',
      'subcategory': 'Vegetales',
      'type': 'fresco',
      'image': 'assets/food/vegetables/pods/vegetable-okra.webp',
    },
    {
      'name': 'Naranja',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Cítricos',
      'type': 'fresco',
      'image': 'assets/food/fruits/citrus/fruit-orange.webp',
    },
    {
      'name': 'Orégano',
      'category': 'especias',
      'default_unit': 'g',
      'subcategory': 'Especias',
      'type': 'despensa',
      'image': 'assets/food/spices/dried-herbs/spice-oregano.webp',
    },
    {
      'name': 'Paleta (Lollipop)',
      'category': 'otros',
      'default_unit': 'unidad',
      'subcategory': 'Dulces',
      'type': 'snack',
      'image': 'assets/food/snacks/candy/snack-lollipop.webp',
    },
    {
      'name': 'Palomitas de maíz instantáneas',
      'category': 'otros',
      'default_unit': 'paquete',
      'subcategory': 'Snacks',
      'type': 'snack',
      'image': 'assets/food/snacks/popcorn/snack-instant-popcorn.webp',
    },
    {
      'name': 'Pan cuadrado',
      'category': 'granos',
      'default_unit': 'paquete',
      'subcategory': 'Panadería',
      'type': 'panaderia',
      'image': 'assets/food/bakery/bread/bakery-sliced-bread.webp',
    },
    {
      'name': 'Pan de agua',
      'category': 'granos',
      'default_unit': 'unidad',
      'subcategory': 'Panadería',
      'type': 'panaderia',
      'image': 'assets/food/bakery/bread/bakery-water-bread.webp',
    },
    {
      'name': 'Papa',
      'category': 'víveres',
      'default_unit': 'lb',
      'subcategory': 'Tubérculos',
      'type': 'fresco',
      'image': 'assets/food/vegetables/roots/vegetable-potato.webp',
    },
    {
      'name': 'Papel aluminio',
      'category': 'otros',
      'default_unit': 'unidad',
      'subcategory': 'Hogar',
      'type': 'hogar',
      'image': 'assets/food/misc/household/misc-aluminum-foil.webp',
    },
    {
      'name': 'Pasas',
      'category': 'otros',
      'default_unit': 'paquete',
      'subcategory': 'Frutas secas',
      'type': 'snack',
      'image': 'assets/food/snacks/dried-fruit/snack-raisins.webp',
    },
    {
      'name': 'Pasta dental',
      'category': 'otros',
      'default_unit': 'unidad',
      'subcategory': 'Cuidado personal',
      'type': 'hogar',
      'image': 'assets/food/misc/personal-care/misc-toothpaste.webp',
    },
    {
      'name': 'Pera marrón',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Peras',
      'type': 'fresco',
      'image': 'assets/food/fruits/pears/fruit-brown-pear.webp',
    },
    {
      'name': 'Pera roja',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Peras',
      'type': 'fresco',
      'image': 'assets/food/fruits/pears/fruit-red-pear.webp',
    },
    {
      'name': 'Pera verde',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Peras',
      'type': 'fresco',
      'image': 'assets/food/fruits/pears/fruit-green-pear.webp',
    },
    {
      'name': 'Perejil',
      'category': 'víveres',
      'default_unit': 'paquete',
      'subcategory': 'Hierbas',
      'type': 'fresco',
      'image': 'assets/food/vegetables/herbs/vegetable-parsley.webp',
    },
    {
      'name': 'Pescado',
      'category': 'carnes',
      'default_unit': 'lb',
      'subcategory': 'Pescados y mariscos',
      'type': 'proteina',
      'image': 'assets/food/meats/fish-seafood/meat-fish.webp',
    },
    {
      'name': 'Pimienta',
      'category': 'especias',
      'default_unit': 'g',
      'subcategory': 'Especias',
      'type': 'despensa',
      'image': 'assets/food/spices/ground-spices/spice-pepper.webp',
    },
    {
      'name': 'Plátano maduro',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Frutas tropicales',
      'type': 'fresco',
      'image': 'assets/food/fruits/tropical/fruit-ripe-plantain.webp',
    },
    {
      'name': 'Plátano verde',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Frutas tropicales',
      'type': 'fresco',
      'image': 'assets/food/fruits/tropical/fruit-green-plantain.webp',
    },
    {
      'name': 'Pollo',
      'category': 'carnes',
      'default_unit': 'lb',
      'subcategory': 'Carnes',
      'type': 'proteina',
      'image': 'assets/food/meats/poultry/meat-chicken.webp',
    },
    {
      'name': 'Queso',
      'category': 'lácteos',
      'default_unit': 'lb',
      'subcategory': 'Lácteos',
      'type': 'fresco',
      'image': 'assets/food/dairy/cheese/dairy-cheese.webp',
    },
    {
      'name': 'Queso para freír',
      'category': 'lácteos',
      'default_unit': 'lb',
      'subcategory': 'Lácteos',
      'type': 'fresco',
      'image': 'assets/food/dairy/cheese/dairy-frying-cheese.webp',
    },
    {
      'name': 'Red Rock',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Refrescos',
      'type': 'bebida',
      'image': 'assets/food/beverages/sodas/beverage-red-rock.webp',
    },
    {
      'name': 'Res',
      'category': 'carnes',
      'default_unit': 'lb',
      'subcategory': 'Carnes',
      'type': 'proteina',
      'image': 'assets/food/meats/beef/meat-beef.webp',
    },
    {
      'name': 'Res molida',
      'category': 'carnes',
      'default_unit': 'lb',
      'subcategory': 'Carnes',
      'type': 'proteina',
      'image': 'assets/food/meats/beef/meat-ground-beef.webp',
    },
    {
      'name': 'Ron',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Bebidas alcohólicas',
      'type': 'bebida',
      'image': 'assets/food/beverages/alcoholic/beverage-rum.webp',
    },
    {
      'name': 'Sal',
      'category': 'condimentos',
      'default_unit': 'lb',
      'subcategory': 'Condimentos',
      'type': 'despensa',
      'image': 'assets/food/condiments/seasonings/condiment-salt.webp',
    },
    {
      'name': 'Salami',
      'category': 'carnes',
      'default_unit': 'lb',
      'subcategory': 'Embutidos',
      'type': 'proteina',
      'image': 'assets/food/meats/processed/meat-salami.webp',
    },
    {
      'name': 'Salchichas',
      'category': 'carnes',
      'default_unit': 'paquete',
      'subcategory': 'Embutidos',
      'type': 'proteina',
      'image': 'assets/food/meats/processed/meat-sausages.webp',
    },
    {
      'name': 'Salsa de tomate',
      'category': 'condimentos',
      'default_unit': 'unidad',
      'subcategory': 'Salsas',
      'type': 'despensa',
      'image': 'assets/food/condiments/sauces/condiment-tomato-sauce.webp',
    },
    {
      'name': 'Sandía',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Frutas',
      'type': 'fresco',
      'image': 'assets/food/fruits/melons/fruit-watermelon.webp',
    },
    {
      'name': 'Sardinas (Sardines)',
      'category': 'carnes',
      'default_unit': 'lata',
      'subcategory': 'Enlatados',
      'type': 'despensa',
      'image': 'assets/food/canned/fish/canned-sardines.webp',
    },
    {
      'name': 'Sazón',
      'category': 'condimentos',
      'default_unit': 'paquete',
      'subcategory': 'Condimentos',
      'type': 'despensa',
      'image': 'assets/food/condiments/seasonings/condiment-seasoning.webp',
    },
    {
      'name': 'Servilletas',
      'category': 'otros',
      'default_unit': 'paquete',
      'subcategory': 'Hogar',
      'type': 'hogar',
      'image': 'assets/food/misc/household/misc-napkins.webp',
    },
    {
      'name': 'Sopita sazonadora',
      'category': 'condimentos',
      'default_unit': 'unidad',
      'subcategory': 'Condimentos',
      'type': 'despensa',
      'image': 'assets/food/condiments/seasonings/condiment-bouillon.webp',
    },
    {
      'name': 'Sprite',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Refrescos',
      'type': 'bebida',
      'image': 'assets/food/beverages/sodas/beverage-sprite.webp',
    },
    {
      'name': 'Tayota',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Vegetales',
      'type': 'fresco',
      'image': 'assets/food/vegetables/squash/vegetable-chayote.webp',
    },
    {
      'name': 'Tomate',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Vegetales',
      'type': 'fresco',
      'image': 'assets/food/vegetables/nightshades/vegetable-tomato.webp',
    },
    {
      'name': 'Uva roja',
      'category': 'víveres',
      'default_unit': 'lb',
      'subcategory': 'Uvas',
      'type': 'fresco',
      'image': 'assets/food/fruits/grapes/fruit-red-grape.webp',
    },
    {
      'name': 'Uva verde',
      'category': 'víveres',
      'default_unit': 'lb',
      'subcategory': 'Uvas',
      'type': 'fresco',
      'image': 'assets/food/fruits/grapes/fruit-green-grape.webp',
    },
    {
      'name': 'Vainilla',
      'category': 'especias',
      'default_unit': 'unidad',
      'subcategory': 'Especias',
      'type': 'despensa',
      'image': 'assets/food/spices/extracts/spice-vanilla.webp',
    },
    {
      'name': 'Vino',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Bebidas alcohólicas',
      'type': 'bebida',
      'image': 'assets/food/beverages/alcoholic/beverage-wine.webp',
    },
    {
      'name': 'Vive100',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Bebidas energéticas',
      'type': 'bebida',
      'image': 'assets/food/beverages/energy-drinks/beverage-vive100.webp',
    },
    {
      'name': 'Vodka',
      'category': 'bebidas',
      'default_unit': 'unidad',
      'subcategory': 'Bebidas alcohólicas',
      'type': 'bebida',
      'image': 'assets/food/beverages/alcoholic/beverage-vodka.webp',
    },
    {
      'name': 'Yogurt',
      'category': 'lácteos',
      'default_unit': 'unidad',
      'subcategory': 'Lácteos',
      'type': 'fresco',
      'image': 'assets/food/dairy/yogurt/dairy-yogurt.webp',
    },
    {
      'name': 'Yuca',
      'category': 'víveres',
      'default_unit': 'lb',
      'subcategory': 'Tubérculos',
      'type': 'fresco',
      'image': 'assets/food/vegetables/roots/vegetable-cassava.webp',
    },
    {
      'name': 'Zanahoria',
      'category': 'víveres',
      'default_unit': 'lb',
      'subcategory': 'Vegetales',
      'type': 'fresco',
      'image': 'assets/food/vegetables/roots/vegetable-carrot.webp',
    },
    {
      'name': 'Zapote',
      'category': 'víveres',
      'default_unit': 'unidad',
      'subcategory': 'Frutas tropicales',
      'type': 'fresco',
      'image': 'assets/food/fruits/tropical/fruit-sapote.webp',
    },
  ];
  static const Map<String, String> _seedIngredientImageAssets = {
    '7 up': 'assets/food/beverages/sodas/beverage-seven-up.webp',
    '911': 'assets/food/beverages/sodas/beverage-911.webp',
    'aceite': 'assets/food/condiments/oils/condiment-vegetable-oil.png',
    'aceite de oliva': 'assets/food/condiments/oils/condiment-olive-oil.webp',
    'aceite vegetal': 'assets/food/condiments/oils/condiment-vegetable-oil.png',
    'aderezo': 'assets/food/condiments/dressings/condiment-dressing.webp',
    'agua': 'assets/food/beverages/water/beverage-water.jpeg',
    'aguacate': 'assets/food/fruits/tropical/fruit-avocado.jpg',
    'ají cubanela':
        'assets/food/vegetables/peppers/vegetable-cubanela-pepper.jpeg',
    'aji cubanela':
        'assets/food/vegetables/peppers/vegetable-cubanela-pepper.jpeg',
    'aji rojo': 'assets/food/vegetables/peppers/vegetable-red-pepper.jpeg',
    'ají rojo': 'assets/food/vegetables/peppers/vegetable-red-pepper.jpeg',
    'apio': 'assets/food/vegetables/stems/vegetable-celery.webp',
    'arenque': 'assets/food/meats/fish-seafood/meat-herring.jpeg',
    'arroz': 'assets/food/grains/rice/grain-white-rice.jpeg',
    'arroz blanco': 'assets/food/grains/rice/grain-white-rice.jpeg',
    'atún': 'assets/food/canned/fish/canned-tuna.webp',
    'atun': 'assets/food/canned/fish/canned-tuna.webp',
    'auyama': 'assets/food/vegetables/squash/vegetable-pumpkin.jpeg',
    'avena': 'assets/food/grains/cereals/grain-oats.jpg',
    'azúcar': 'assets/food/condiments/sweeteners/condiment-sugar.webp',
    'azucar': 'assets/food/condiments/sweeteners/condiment-sugar.webp',
    'bacalao': 'assets/food/meats/fish-seafood/meat-codfish.webp',
    'batata': 'assets/food/vegetables/roots/vegetable-sweet-potato.jpeg',
    'bizcocho': 'assets/food/bakery/cakes/bakery-cake.webp',
    'canela': 'assets/food/spices/ground-spices/spice-cinnamon.webp',
    'cebolla': 'assets/food/vegetables/bulbs/vegetable-onion.png',
    'cebolla roja': 'assets/food/vegetables/bulbs/vegetable-red-onion.webp',
    'cerdo': 'assets/food/meats/pork/meat-pork.webp',
    'cerveza brahma': 'assets/food/beverages/beer/beverage-brahma-beer.webp',
    'cerveza one': 'assets/food/beverages/beer/beverage-one-beer.png',
    'cerveza presidente':
        'assets/food/beverages/beer/beverage-presidente-beer.webp',
    'cheetos': 'assets/food/snacks/chips/snack-cheetos.webp',
    'chivo': 'assets/food/meats/goat/meat-goat.webp',
    'choco rica': 'assets/food/beverages/dairy-drinks/beverage-choco-rica.webp',
    'chocolate en tabla':
        'assets/food/bakery/chocolate/bakery-chocolate-bar.webp',
    'chuleta': 'assets/food/meats/pork/meat-pork-chop.webp',
    'chuleta de cerdo': 'assets/food/meats/pork/meat-pork-chop.webp',
    'cilantro': 'assets/food/vegetables/herbs/vegetable-cilantro.webp',
    'clavo dulce': 'assets/food/spices/ground-spices/spice-clove.webp',
    'coca cola': 'assets/food/beverages/sodas/beverage-coca-cola.webp',
    'coca-cola': 'assets/food/beverages/sodas/beverage-coca-cola.webp',
    'cremola': 'assets/food/grains/dessert-mixes/grain-cremola.webp',
    'doritos': 'assets/food/snacks/chips/snack-doritos.webp',
    'dulce de chocolate': 'assets/food/snacks/candy/snack-chocolate-candy.webp',
    'enjuague bucal': 'assets/food/misc/personal-care/misc-mouthwash.webp',
    'ensure': 'assets/food/beverages/nutritional/beverage-ensure.webp',
    'four loko': 'assets/food/beverages/alcoholic/beverage-four-loko.webp',
    'fresa': 'assets/food/fruits/berries/fruit-strawberry-desktop.webp',
    'galletas': 'assets/food/snacks/cookies/snack-cookies.webp',
    'gatorade': 'assets/food/beverages/sports-drinks/beverage-gatorade.webp',
    'gomitas': 'assets/food/snacks/candy/snack-gummy-candy.webp',
    'gomitas dulce': 'assets/food/snacks/candy/snack-gummy-candy.webp',
    'guandules': 'assets/food/legumes/beans/legume-pigeon-peas.jpeg',
    'habas': 'assets/food/legumes/beans/legume-fava-beans.webp',
    'habichuelas negras': 'assets/food/legumes/beans/legume-black-beans.webp',
    'habichuelas rojas': 'assets/food/legumes/beans/legume-red-beans.webp',
    'harina de maíz': 'assets/food/grains/flours/grain-corn-flour.webp',
    'harina de maiz': 'assets/food/grains/flours/grain-corn-flour.webp',
    'harina de trigo': 'assets/food/grains/flours/grain-wheat-flour.webp',
    'hielo': 'assets/food/misc/frozen/misc-ice.webp',
    'hilo dental': 'assets/food/misc/personal-care/misc-dental-floss.webp',
    'hojuelitas': 'assets/food/snacks/chips/snack-chips.webp',
    'huevos': 'assets/food/dairy/eggs/dairy-eggs.webp',
    'jalea': 'assets/food/condiments/sweeteners/condiment-jelly.webp',
    'jelly': 'assets/food/condiments/sweeteners/condiment-jelly.webp',
    'jamón': 'assets/food/meats/processed/meat-ham.webp',
    'jamon': 'assets/food/meats/processed/meat-ham.webp',
    'jugo de naranja':
        'assets/food/beverages/juices/beverage-orange-juice.webp',
    'jugo de-naranja':
        'assets/food/beverages/juices/beverage-orange-juice.webp',
    'ketchup': 'assets/food/condiments/sauces/condiment-ketchup.webp',
    'kola real': 'assets/food/beverages/sodas/beverage-kola-real.webp',
    'lays': 'assets/food/snacks/chips/snack-lays.webp',
    'leche': 'assets/food/dairy/milk/dairy-milk.webp',
    'leche condensada': 'assets/food/dairy/milk/dairy-condensed-milk.webp',
    'leche de coco': 'assets/food/dairy/milk/dairy-coconut-milk.webp',
    'leche en polvo': 'assets/food/dairy/milk/dairy-powdered-milk.webp',
    'leche evaporada': 'assets/food/dairy/milk/dairy-evaporated-milk.webp',
    'limón': 'assets/food/fruits/citrus/fruit-lime.jpg',
    'limon': 'assets/food/fruits/citrus/fruit-lime.jpg',
    'longaniza': 'assets/food/meats/processed/meat-longaniza.webp',
    'maíz': 'assets/food/grains/corn/grain-corn.webp',
    'maiz': 'assets/food/grains/corn/grain-corn.webp',
    'malta india': 'assets/food/beverages/malt/beverage-malta-india.webp',
    'malta morena': 'assets/food/beverages/malt/beverage-malta-morena.webp',
    'malta tiegerbrain':
        'assets/food/beverages/malt/beverage-malta-tigerbrain.webp',
    'malta tigerbrain':
        'assets/food/beverages/malt/beverage-malta-tigerbrain.webp',
    'mandarina': 'assets/food/fruits/citrus/fruit-tangerine.webp',
    'mantequilla': 'assets/food/dairy/butter/dairy-butter.webp',
    'manzana amarilla': 'assets/food/fruits/apples/fruit-yellow-apple.webp',
    'manzana fuji': 'assets/food/fruits/apples/fruit-fuji-apple.webp',
    'manzana gala': 'assets/food/fruits/apples/fruit-gala-apple.webp',
    'manzana roja': 'assets/food/fruits/apples/fruit-red-apple.webp',
    'manzana verde': 'assets/food/fruits/apples/fruit-green-apple.webp',
    'marshmallow': 'assets/food/snacks/candy/snack-marshmallow.webp',
    'marshmellow': 'assets/food/snacks/candy/snack-marshmallow.webp',
    'mayonesa': 'assets/food/condiments/sauces/condiment-mayonnaise.webp',
    'melón': 'assets/food/fruits/melons/fruit-melon-desktop.webp',
    'molleja de pollo':
        'assets/food/meats/poultry/meat-chicken-gizzards.webp',
    'melon': 'assets/food/fruits/melons/fruit-melon-desktop.webp',
    'molondrón': 'assets/food/vegetables/pods/vegetable-okra.webp',
    'molondron': 'assets/food/vegetables/pods/vegetable-okra.webp',
    'naranja': 'assets/food/fruits/citrus/fruit-orange.webp',
    'nuez moscada': 'assets/food/spices/ground-spices/spice-nutmeg.webp',
    'orégano': 'assets/food/spices/dried-herbs/spice-oregano.webp',
    'oregano': 'assets/food/spices/dried-herbs/spice-oregano.webp',
    'paleta': 'assets/food/snacks/candy/snack-lollipop.webp',
    'paleta lollipo': 'assets/food/snacks/candy/snack-lollipop.webp',
    'palomas de maiz instantanea':
        'assets/food/snacks/popcorn/snack-instant-popcorn.webp',
    'palomitas de maíz instantáneas':
        'assets/food/snacks/popcorn/snack-instant-popcorn.webp',
    'pan cuadrado': 'assets/food/bakery/bread/bakery-sliced-bread.webp',
    'pan de agua': 'assets/food/bakery/bread/bakery-water-bread.webp',
    'papa': 'assets/food/vegetables/roots/vegetable-potato.webp',
    'papel aluminio': 'assets/food/misc/household/misc-aluminum-foil.webp',
    'papel aluminico': 'assets/food/misc/household/misc-aluminum-foil.webp',
    'pasas': 'assets/food/snacks/dried-fruit/snack-raisins.webp',
    'pasta dental': 'assets/food/misc/personal-care/misc-toothpaste.webp',
    'pera marrón': 'assets/food/fruits/pears/fruit-brown-pear.webp',
    'pera marron': 'assets/food/fruits/pears/fruit-brown-pear.webp',
    'pera roja': 'assets/food/fruits/pears/fruit-red-pear.webp',
    'pera verde': 'assets/food/fruits/pears/fruit-green-pear.webp',
    'perejil': 'assets/food/vegetables/herbs/vegetable-parsley.webp',
    'pescado': 'assets/food/meats/fish-seafood/meat-fish.webp',
    'pimienta': 'assets/food/spices/ground-spices/spice-pepper.webp',
    'plátano': 'assets/food/fruits/tropical/fruit-green-plantain.webp',
    'platano': 'assets/food/fruits/tropical/fruit-green-plantain.webp',
    'plátano maduro': 'assets/food/fruits/tropical/fruit-ripe-plantain.webp',
    'plátanos maduros': 'assets/food/fruits/tropical/fruit-ripe-plantain.webp',
    'platanos maduros': 'assets/food/fruits/tropical/fruit-ripe-plantain.webp',
    'banana platano maduro':
        'assets/food/fruits/tropical/fruit-ripe-plantain.webp',
    'plátano verde': 'assets/food/fruits/tropical/fruit-green-plantain.webp',
    'plátanos verdes': 'assets/food/fruits/tropical/fruit-green-plantain.webp',
    'platanos verdes': 'assets/food/fruits/tropical/fruit-green-plantain.webp',
    'pollo': 'assets/food/meats/poultry/meat-chicken.webp',
    'queso': 'assets/food/dairy/cheese/dairy-cheese.webp',
    'queso de freír': 'assets/food/dairy/cheese/dairy-frying-cheese.webp',
    'queso de freir': 'assets/food/dairy/cheese/dairy-frying-cheese.webp',
    'queso para freír': 'assets/food/dairy/cheese/dairy-frying-cheese.webp',
    'queso para freir': 'assets/food/dairy/cheese/dairy-frying-cheese.webp',
    'red rock': 'assets/food/beverages/sodas/beverage-red-rock.webp',
    'repollo': 'assets/food/vegetables/leafy/vegetable-cabbage.webp',
    'res': 'assets/food/meats/beef/meat-beef.webp',
    'res molida': 'assets/food/meats/beef/meat-ground-beef.webp',
    'ron': 'assets/food/beverages/alcoholic/beverage-rum.webp',
    'sal': 'assets/food/condiments/seasonings/condiment-salt.webp',
    'salami': 'assets/food/meats/processed/meat-salami.webp',
    'salchichas': 'assets/food/meats/processed/meat-sausages.webp',
    'salsa de tomate':
        'assets/food/condiments/sauces/condiment-tomato-sauce.webp',
    'sandía': 'assets/food/fruits/melons/fruit-watermelon.webp',
    'sandia': 'assets/food/fruits/melons/fruit-watermelon.webp',
    'sardinas': 'assets/food/canned/fish/canned-sardines.webp',
    'sazón': 'assets/food/condiments/seasonings/condiment-seasoning.webp',
    'sazon': 'assets/food/condiments/seasonings/condiment-seasoning.webp',
    'servilletas': 'assets/food/misc/household/misc-napkins.webp',
    'cervilleta': 'assets/food/misc/household/misc-napkins.webp',
    'seven up': 'assets/food/beverages/sodas/beverage-seven-up.webp',
    'sopita sazonadora':
        'assets/food/condiments/seasonings/condiment-bouillon.webp',
    'sopita (dona gallina, maggi para sazoanr)':
        'assets/food/condiments/seasonings/condiment-bouillon.webp',
    'sprite': 'assets/food/beverages/sodas/beverage-sprite.webp',
    'tabla de chocolate':
        'assets/food/bakery/chocolate/bakery-chocolate-bar.webp',
    'tayota': 'assets/food/vegetables/squash/vegetable-chayote.webp',
    'tomate': 'assets/food/vegetables/nightshades/vegetable-tomato.webp',
    'trigo': 'assets/food/grains/cereals/grain-wheat.webp',
    'tuna': 'assets/food/canned/fish/canned-tuna.webp',
    'uva roja': 'assets/food/fruits/grapes/fruit-red-grape.webp',
    'uva normal': 'assets/food/fruits/grapes/fruit-red-grape.webp',
    'uva verde': 'assets/food/fruits/grapes/fruit-green-grape.webp',
    'vainilla': 'assets/food/spices/extracts/spice-vanilla.webp',
    'vino': 'assets/food/beverages/alcoholic/beverage-wine.webp',
    'vive100': 'assets/food/beverages/energy-drinks/beverage-vive100.webp',
    'vodka': 'assets/food/beverages/alcoholic/beverage-vodka.webp',
    'yogurt': 'assets/food/dairy/yogurt/dairy-yogurt.webp',
    'yuca': 'assets/food/vegetables/roots/vegetable-cassava.webp',
    'zanahoria': 'assets/food/vegetables/roots/vegetable-carrot.webp',
    'zapote': 'assets/food/fruits/tropical/fruit-sapote.webp',
  };
  static String? _seedIngredientImageAsset(String name) {
    final key = name.trim().toLowerCase();
    final direct = _seedIngredientImageAssets[key];
    if (direct != null && direct.isNotEmpty) return direct;
    final normalized = _normalizeFoodLookupKey(name);
    final normalizedDirect = _seedIngredientImageAssets[normalized];
    if (normalizedDirect != null && normalizedDirect.isNotEmpty) {
      return normalizedDirect;
    }
    final meta = _seedFoodMeta(name);
    final img = meta?['image'];
    if (img != null && img.isNotEmpty) return img;
    final byName = _normalizedSeedImageByName[normalized];
    if (byName != null && byName.isNotEmpty) return byName;
    if (normalized.endsWith('es')) {
      final s =
          _normalizedSeedImageByName[normalized.substring(
            0,
            normalized.length - 2,
          )];
      if (s != null) return s;
    }
    if (normalized.endsWith('s')) {
      final s =
          _normalizedSeedImageByName[normalized.substring(
            0,
            normalized.length - 1,
          )];
      if (s != null) return s;
    }
    return null;
  }

  /// Legacy imports stored accented Spanish characters as `?`. Repair the
  /// known tokens before building lookup keys or display names so duplicate
  /// rows converge instead of surviving as separate catalog entries.
  static const Map<String, String> _foodMojibake = {
    'palomitas de ma?z instant?neas': 'palomitas de maíz instantáneas',
    'queso para fre?r': 'queso para freír',
    'queso de fre?r': 'queso de freír',
    'harina de ma?z': 'harina de maíz',
    'aj? cubanela': 'ají cubanela',
    'aj?cubanela': 'ají cubanela',
    'aj? rojo': 'ají rojo',
    'aj?rojo': 'ají rojo',
    'az?car': 'azúcar',
    'jam?n': 'jamón',
    'k?tchup': 'kétchup',
    'lim?n': 'limón',
    'ma?z': 'maíz',
    'mel?n': 'melón',
    'molondr?n': 'molondrón',
    'or?gano': 'orégano',
    'paname?o': 'panameño',
    'pera marr?n': 'pera marrón',
    'instant?neas': 'instantáneas',
    'pl?tanos': 'plátanos',
    'pl?tano': 'plátano',
    'pud?n': 'pudín',
    'sand?a': 'sandía',
    'saz?n': 'sazón',
    'seg?n': 'según',
    'v?veres': 'víveres',
    'l?cteos': 'lácteos',
    'fre?r': 'freír',
  };

  static String _repairFoodMojibake(String value) {
    var repaired = value;
    _foodMojibake.forEach((bad, good) {
      if (!repaired.toLowerCase().contains(bad)) return;
      repaired = repaired.replaceAll(
        RegExp(RegExp.escape(bad), caseSensitive: false),
        good,
      );
    });
    return repaired;
  }

  static String _normalizeFoodLookupKey(String value) {
    var key = _repairFoodMojibake(value).trim().toLowerCase();
    const replacements = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
      'ñ': 'n',
    };
    replacements.forEach((k, v) => key = key.replaceAll(k, v));
    key = key
        .replaceAll('??', 'a')
        .replaceAll('??', 'e')
        .replaceAll('??', 'i')
        .replaceAll('??', 'o')
        .replaceAll('??', 'u')
        .replaceAll('??', 'n')
        .replaceAll('?', '');
    key = key.replaceAll(RegExp(r'[^a-z0-9 ]+'), ' ');
    key = key.replaceAll(RegExp(r'\s+'), ' ').trim();
    return key;
  }

  static Map<String, String>? _normalizedSeedImageByNameCache;
  static Map<String, String> get _normalizedSeedImageByName {
    final cached = _normalizedSeedImageByNameCache;
    if (cached != null) return cached;
    final map = <String, String>{};
    try {
      for (final item in _seedFoodCatalog) {
        try {
          final name = item['name'] ?? '';
          final image = item['image'] ?? '';
          if (name.isEmpty || image.isEmpty) continue;
          map[_normalizeFoodLookupKey(name)] = image;
        } catch (_) {}
      }
    } catch (_) {}
    _normalizedSeedImageByNameCache = map;
    return map;
  }

  static const Set<String> _placeholderIngredients = {
    'ingredientes segun receta original',
    'ingredients per original recipe',
  };

  /// Seed rows replaced by a merged recipe. They are soft-deleted so upgrades
  /// stop showing the duplicate cards while user recipes are left untouched.
  static const List<String> _retiredSeedDishIds = [
    'ec9b4fa3-58e1-5c77-bd19-30002d217a30',
    '64e51daf-62b4-5623-978c-8400f875d49e',
  ];

  static bool _isPlaceholderIngredient(String name) {
    final key = _normalizeFoodLookupKey(name);
    return _placeholderIngredients.contains(key) ||
        key.startsWith('ingredientes seg') ||
        key.startsWith('ingredients per');
  }

  static Future<void> syncFoodAssets(Database db) async {
    try {
      final raw = await rootBundle.loadString('assets/data/food_assets.json');
      final items = (jsonDecode(raw) as List<Object?>)
          .whereType<Map<String, Object?>>()
          .toList();
      final now = DateTime.now().toUtc().toIso8601String();

      final existing = <Map<String, Object?>>[];
      final foodCatalogI18n = await _loadFoodCatalogI18n();
      for (final row in await db.query(
        'ingredients',
        columns: [
          'id',
          'name',
          'image_asset',
          'category',
          'source',
          'default_unit',
          'translations_json',
          'deleted_at',
        ],
        where: 'deleted_at IS NULL',
      )) {
        existing.add(Map<String, Object?>.from(row));
      }

      final byKey = <String, List<Map<String, Object?>>>{};
      void indexRow(Map<String, Object?> row) {
        final key = _foodMatchKey((row['name'] as String?) ?? '');
        if (key.isEmpty) return;
        byKey.putIfAbsent(key, () => []).add(row);
      }

      for (final row in existing) {
        indexRow(row);
      }

      Map<String, Object?>? findMatch(String name, List<String> aliases) {
        final keys = <String>[
          _foodMatchKey(name),
          ...aliases.map(_foodMatchKey),
        ]..removeWhere((key) => key.isEmpty);
        for (final key in keys) {
          final matches = byKey[key];
          if (matches != null && matches.isNotEmpty) {
            return matches.first;
          }
        }
        return null;
      }

      Future<void> insertAliases(
        String ingredientId,
        List<String> aliases,
      ) async {
        for (final alias in aliases) {
          final key = _normalizeFoodLookupKey(alias);
          if (key.isEmpty) continue;
          try {
            await db.insert('ingredient_aliases', {
              'id': _stableId('alias:$ingredientId:$key'),
              'ingredient_id': ingredientId,
              'alias': alias,
              'created_at': now,
              'updated_at': now,
            }, conflictAlgorithm: ConflictAlgorithm.ignore);
          } catch (_) {}
        }
      }

      for (final item in items) {
        try {
          final image = (item['path'] as String?)?.trim() ?? '';
          final rawName = (item['name'] as String?)?.trim() ?? '';
          final name = _titleCaseFoodName(rawName);
          if (name.isEmpty) continue;
          final category = _foodAssetCategory(item);
          final defaultUnit = _foodAssetDefaultUnit(name, category);
          final aliases = ((item['aliases'] as List<Object?>?) ?? const [])
              .whereType<String>()
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList();

          final match = findMatch(name, aliases);
          if (match != null) {
            final updates = <String, Object?>{};
            final currentImage = (match['image_asset'] as String?) ?? '';
            if (image.isNotEmpty && currentImage != image) {
              updates['image_asset'] = image;
            }
            final currentName = (match['name'] as String?) ?? '';
            final isSeed = (match['source'] as String?) == 'seed';
            final curNameIsLower = currentName == currentName.toLowerCase();
            final curIsBilingual =
                currentName.contains('(') && currentName.contains(')');
            final curNeedsRepair =
                _titleCaseFoodName(currentName) != currentName;
            final nameIsFree =
                !byKey.containsKey(_foodMatchKey(name)) ||
                identical(byKey[_foodMatchKey(name)]!.first, match);
            if (name.isNotEmpty &&
                currentName != name &&
                nameIsFree &&
                (isSeed ||
                    curNameIsLower ||
                    curIsBilingual ||
                    curNeedsRepair)) {
              updates['name'] = name;
            }
            final currentCat = (match['category'] as String?) ?? '';
            final canonicalCat = _canonicalFoodCategory(currentCat);
            if (category.isNotEmpty && canonicalCat != category) {
              updates['category'] = category;
            } else if (currentCat != canonicalCat) {
              updates['category'] = canonicalCat;
            }
            final currentUnit = (match['default_unit'] as String?) ?? '';
            if (currentUnit.isEmpty) updates['default_unit'] = defaultUnit;
            if (isSeed) {
              final catalogTranslations = _lookupFoodI18n(foodCatalogI18n, [
                name,
                currentName,
                ...aliases,
              ]);
              final mergedTranslations = _mergeFoodTranslations(
                existingJson: match['translations_json'] as String?,
                spanishName: name.isNotEmpty ? name : currentName,
                catalogTranslations: catalogTranslations,
                englishOverride:
                    _englishIngredientNames[name] ??
                    _englishIngredientNames[currentName],
              );
              if (mergedTranslations != null &&
                  mergedTranslations != match['translations_json']) {
                updates['translations_json'] = mergedTranslations;
              }
            }

            if (updates.isNotEmpty) {
              updates['updated_at'] = now;
              try {
                await db.update(
                  'ingredients',
                  updates,
                  where: 'id = ?',
                  whereArgs: [match['id']],
                );
                match.addAll(updates);
              } catch (_) {
                // A unique name collision is resolved by the tidy-up pass below.
                updates.remove('name');
                if (updates.length > 1) {
                  try {
                    await db.update(
                      'ingredients',
                      updates,
                      where: 'id = ?',
                      whereArgs: [match['id']],
                    );
                    match.addAll(updates);
                  } catch (_) {}
                }
              }
            }
            await insertAliases(match['id']! as String, aliases);
            continue;
          }

          final id = _stableId('food-asset:${_foodMatchKey(name)}');
          final catalogTranslations = _lookupFoodI18n(foodCatalogI18n, [
            name,
            ...aliases,
          ]);
          final insertTranslations = <String, String>{
            'es': name,
            ...catalogTranslations,
            if (_englishIngredientNames.containsKey(name))
              'en': _englishIngredientNames[name]!,
          };
          final row = <String, Object?>{
            'id': id,
            'name': name,
            'category': category,
            'source': 'seed',
            'default_unit': defaultUnit,
            'translations_json': jsonEncode(insertTranslations),
            'created_at': now,
            'updated_at': now,
            'deleted_at': null,
            if (image.isNotEmpty) 'image_asset': image,
          };
          await db.insert(
            'ingredients',
            row,
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
          final persisted = await db.query(
            'ingredients',
            columns: [
              'id',
              'name',
              'image_asset',
              'category',
              'source',
              'default_unit',
              'deleted_at',
            ],
            where: 'name = ?',
            whereArgs: [name],
            limit: 1,
          );
          if (persisted.isEmpty) continue;
          final stored = Map<String, Object?>.from(persisted.single);
          existing.add(stored);
          indexRow(stored);
          await insertAliases(stored['id']! as String, aliases);
        } catch (_) {}
      }

      await _tidyIngredientCatalog(db, existing, now);
    } catch (_) {}
  }

  static Future<void> _tidyIngredientCatalog(
    Database db,
    List<Map<String, Object?>> existing,
    String now,
  ) async {
    final rows = <Map<String, Object?>>[];
    for (final row in await db.query(
      'ingredients',
      columns: ['id', 'name', 'image_asset', 'category', 'source'],
      where: 'deleted_at IS NULL',
    )) {
      rows.add(Map<String, Object?>.from(row));
    }

    // 1. Normalize category keys that came from legacy/mojibake imports.
    for (final row in rows) {
      final current = (row['category'] as String?) ?? '';
      final canonical = _canonicalFoodCategory(current);
      if (canonical != current) {
        try {
          await db.update(
            'ingredients',
            {'category': canonical, 'updated_at': now},
            where: 'id = ?',
            whereArgs: [row['id']],
          );
          row['category'] = canonical;
        } catch (_) {}
      }
    }

    // 2. Merge rows that only differ by case, accents or pluralization.
    final groups = <String, List<Map<String, Object?>>>{};
    for (final row in rows) {
      // User-created catalog entries keep their literal names; re-seeding must
      // never rewrite content the user typed.
      if (row['source'] == 'user') continue;
      final key = _foodMatchKey((row['name'] as String?) ?? '');
      if (key.isEmpty) continue;
      groups.putIfAbsent(key, () => []).add(row);
    }

    for (final group in groups.values) {
      if (group.length < 2) continue;
      final keeper = _pickIngredientKeeper(group);
      final keeperId = keeper['id']! as String;
      final keeperName = _titleCaseFoodName((keeper['name'] as String?) ?? '');
      final remaining = group.where((row) => row['id'] != keeperId).toList();
      for (final dup in remaining) {
        await _mergeIngredientRows(db, keeperId, dup, now);
        rows.removeWhere((row) => row['id'] == dup['id']);
      }
      keeper['name'] = keeperName;
      if (keeperName.isNotEmpty &&
          keeperName != (await _ingredientName(db, keeperId))) {
        try {
          await db.update(
            'ingredients',
            {'name': keeperName, 'updated_at': now},
            where: 'id = ?',
            whereArgs: [keeperId],
          );
        } catch (_) {}
      }
    }

    // 3. Title-case any remaining lowercase catalog names. User entries are
    // left untouched so their literal spelling is preserved.
    for (final row in rows) {
      if (row['source'] == 'user') continue;
      final current = (row['name'] as String?) ?? '';
      if (_isPlaceholderIngredient(current)) continue;
      final repaired = _titleCaseFoodName(current);
      if (repaired.isEmpty || repaired == current) continue;
      try {
        await db.update(
          'ingredients',
          {'name': repaired, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [row['id']],
        );
        row['name'] = repaired;
      } catch (_) {}
    }

    // 4. Drop the import placeholder ingredient and its recipe references.
    for (final row in rows) {
      final name = (row['name'] as String?) ?? '';
      if (!_isPlaceholderIngredient(name)) continue;
      final id = row['id']! as String;
      try {
        await db.update(
          'dish_ingredients',
          {'deleted_at': now, 'updated_at': now},
          where: 'ingredient_id = ?',
          whereArgs: [id],
        );
        await db.update(
          'assumed_basics',
          {'deleted_at': now, 'updated_at': now},
          where: 'ingredient_id = ?',
          whereArgs: [id],
        );
        await db.update(
          'pantry_items',
          {'ingredient_id': null, 'updated_at': now},
          where: 'ingredient_id = ?',
          whereArgs: [id],
        );
        await db.update(
          'shopping_items',
          {'ingredient_id': null, 'updated_at': now},
          where: 'ingredient_id = ?',
          whereArgs: [id],
        );
        await db.update(
          'ingredients',
          {
            'deleted_at': now,
            'updated_at': now,
            'name': '$name [${id.substring(0, 6)}]',
          },
          where: 'id = ?',
          whereArgs: [id],
        );
      } catch (_) {}
    }
  }

  static Map<String, Object?> _pickIngredientKeeper(
    List<Map<String, Object?>> group,
  ) {
    var best = group.first;
    var bestScore = -1;
    for (final row in group) {
      final name = (row['name'] as String?) ?? '';
      final image = (row['image_asset'] as String?) ?? '';
      var score = 0;
      if ((row['source'] as String?) == 'seed') score += 4;
      if (image.isNotEmpty) score += 3;
      if (name.isNotEmpty && name != name.toLowerCase()) score += 2;
      if (_titleCaseFoodName(name) == name) score += 1;
      if (score > bestScore) {
        best = row;
        bestScore = score;
      }
    }
    return best;
  }

  static Future<String?> _ingredientName(Database db, String id) async {
    final result = await db.query(
      'ingredients',
      columns: ['name'],
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return result.isEmpty ? null : result.single['name'] as String?;
  }

  static Future<void> _mergeIngredientRows(
    Database db,
    String keeperId,
    Map<String, Object?> duplicate,
    String now,
  ) async {
    final dupId = duplicate['id']! as String;
    if (dupId == keeperId) return;
    try {
      await db.update(
        'ingredients',
        {'updated_at': now},
        where: 'id = ?',
        whereArgs: [keeperId],
      );
      final keeperImage = await db.query(
        'ingredients',
        columns: ['image_asset'],
        where: 'id = ?',
        whereArgs: [keeperId],
        limit: 1,
      );
      final dupImage = (duplicate['image_asset'] as String?) ?? '';
      if (dupImage.isNotEmpty &&
          (keeperImage.isEmpty ||
              ((keeperImage.single['image_asset'] as String?) ?? '').isEmpty)) {
        await db.update(
          'ingredients',
          {'image_asset': dupImage, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [keeperId],
        );
      }

      await db.rawUpdate(
        'UPDATE OR IGNORE dish_ingredients SET ingredient_id = ? WHERE ingredient_id = ?',
        [keeperId, dupId],
      );
      await db.rawUpdate(
        'UPDATE OR IGNORE pantry_items SET ingredient_id = ? WHERE ingredient_id = ?',
        [keeperId, dupId],
      );
      await db.rawUpdate(
        'UPDATE OR IGNORE shopping_items SET ingredient_id = ? WHERE ingredient_id = ?',
        [keeperId, dupId],
      );
      await db.rawUpdate(
        'UPDATE OR IGNORE ingredient_aliases SET ingredient_id = ? WHERE ingredient_id = ?',
        [keeperId, dupId],
      );
      await db.rawUpdate(
        'UPDATE OR IGNORE assumed_basics SET ingredient_id = ? WHERE ingredient_id = ?',
        [keeperId, dupId],
      );
      final leftoverBasics = await db.query(
        'assumed_basics',
        columns: ['id'],
        where: 'ingredient_id = ? AND deleted_at IS NULL',
        whereArgs: [dupId],
      );
      for (final row in leftoverBasics) {
        await db.update(
          'assumed_basics',
          {'deleted_at': now, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [row['id']],
        );
      }
      final dupName = (duplicate['name'] as String?) ?? 'ingrediente';
      await db.update(
        'ingredients',
        {
          'deleted_at': now,
          'updated_at': now,
          'name': '$dupName [${dupId.substring(0, 6)}]',
        },
        where: 'id = ?',
        whereArgs: [dupId],
      );
    } catch (_) {}
  }

  /// Bilingual leftovers and legacy variants that refer to the same food.
  /// Keys are already normalized/singularized by [_foodMatchKey].
  static const Map<String, String> _foodSynonyms = {
    'atun': 'tuna atun',
    'avena oatmeal': 'avena',
    'paleta lollipop': 'paleta',
    'sardinas sardin': 'sardina',
    'aji cubanel': 'aji cubanela',
    'platanos verd': 'platano verde',
    'platanos maduro': 'platano maduro',
    'queso para freir': 'queso de freir',
  };

  static String _foodMatchKey(String value) {
    var key = _normalizeFoodLookupKey(value);
    key = key.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (key.endsWith('es') && key.length > 4) {
      key = key.substring(0, key.length - 2);
    } else if (key.endsWith('s') && key.length > 3) {
      key = key.substring(0, key.length - 1);
    }
    key = key.trim();
    return _foodSynonyms[key] ?? key;
  }

  static Map<String, Map<String, String>>? _cachedFoodCatalogI18n;

  /// Loads `assets/data/food_catalog_i18n.json` indexed by exact lowercase
  /// Spanish food name first, then normalized [_foodMatchKey].
  static Future<Map<String, Map<String, String>>> _loadFoodCatalogI18n() async {
    if (_cachedFoodCatalogI18n != null) return _cachedFoodCatalogI18n!;
    try {
      final raw = await rootBundle.loadString(
        'assets/data/food_catalog_i18n.json',
      );
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return const <String, Map<String, String>>{};
      }
      final byKey = <String, Map<String, String>>{};
      for (final entry in decoded.entries) {
        final key = entry.key.toString().trim().toLowerCase();
        final value = entry.value;
        if (key.isEmpty || value is! Map) continue;
        final map = <String, String>{};
        for (final locEntry in value.entries) {
          final translated = locEntry.value?.toString().trim() ?? '';
          if (translated.isNotEmpty) {
            map[locEntry.key.toString()] = translated;
          }
        }
        if (map.isEmpty) continue;
        byKey[key] = map;
        byKey.putIfAbsent(_foodMatchKey(key), () => map);
      }
      _cachedFoodCatalogI18n = byKey;
      return byKey;
    } catch (_) {
      return const <String, Map<String, String>>{};
    }
  }

  static Map<String, String> _lookupFoodI18n(
    Map<String, Map<String, String>> index,
    Iterable<String> candidates,
  ) {
    for (final raw in candidates) {
      final exact = raw.trim().toLowerCase();
      if (exact.isNotEmpty) {
        final hit = index[exact];
        if (hit != null) return hit;
        final fuzzy = index[_foodMatchKey(raw)];
        if (fuzzy != null) return fuzzy;
      }
    }
    return const <String, String>{};
  }

  static String? _mergeFoodTranslations({
    required String? existingJson,
    required String spanishName,
    required Map<String, String> catalogTranslations,
    String? englishOverride,
  }) {
    if (catalogTranslations.isEmpty && englishOverride == null) return null;
    final merged = <String, String>{};
    if (existingJson != null && existingJson.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(existingJson);
        if (decoded is Map) {
          for (final entry in decoded.entries) {
            final value = entry.value?.toString().trim() ?? '';
            if (value.isNotEmpty) {
              merged[entry.key.toString()] = value;
            }
          }
        }
      } catch (_) {}
    }
    for (final entry in catalogTranslations.entries) {
      merged.putIfAbsent(entry.key, () => entry.value);
    }
    if (spanishName.trim().isNotEmpty) {
      merged['es'] = spanishName.trim();
    }
    if (englishOverride != null && englishOverride.trim().isNotEmpty) {
      merged['en'] = englishOverride.trim();
    }
    return jsonEncode(merged);
  }

  static String _canonicalFoodCategory(String raw) {
    final key = _normalizeFoodLookupKey(raw);
    if (key.isEmpty) return 'otros';
    if (key == 'viveres' ||
        (key.startsWith('v') && key.endsWith('veres')) ||
        key.contains('viver')) {
      return 'viveres';
    }
    if (key == 'lacteos' ||
        (key.startsWith('l') && key.endsWith('cteos')) ||
        key.contains('lacte')) {
      return 'lacteos';
    }
    if (key.contains('grano')) return 'granos';
    if (key.contains('carne')) return 'carnes';
    if (key.contains('bebida')) return 'bebidas';
    if (key.contains('condimento')) return 'condimentos';
    if (key.contains('especia')) return 'especias';
    if (key.contains('limpieza') || key.contains('cuidado')) return 'limpieza';
    return 'otros';
  }

  static String _foodAssetCategory(Map<String, Object?> item) {
    final raw = ((item['category'] as String?) ?? '').trim();
    const map = {
      'Frutas': 'viveres',
      'Vegetales': 'viveres',
      'Carnes': 'carnes',
      'Pescados y Mariscos': 'carnes',
      'Lácteos': 'lacteos',
      'Cereales y Granos': 'granos',
      'Panadería y Cereales': 'granos',
      'Legumbres': 'granos',
      'Condimentos': 'condimentos',
      'Especias': 'especias',
      'Bebidas': 'bebidas',
      'Enlatados': 'carnes',
      'Cuidado Personal': 'limpieza',
      'Hogar y Cuidado Personal': 'limpieza',
      'Hogar': 'otros',
      'Congelados': 'otros',
      'Snacks': 'otros',
      'Otros': 'otros',
    };
    return map[raw] ?? 'otros';
  }

  static String _foodAssetDefaultUnit(String name, String category) {
    final n = _normalizeFoodLookupKey(name);
    if (category == 'bebidas') return 'unidad';
    if (n.contains('leche') ||
        n.contains('jugo') ||
        n.contains('aceite') ||
        n.contains('agua')) {
      return 'ml';
    }
    if (n.contains('huevo')) return 'docena';
    if (category == 'carnes' ||
        n.contains('arroz') ||
        n.contains('habichuela') ||
        n.contains('azucar') ||
        n.contains('sal') ||
        n.contains('queso') ||
        n.contains('papa') ||
        n.contains('yuca') ||
        n.contains('batata') ||
        n.contains('zanahoria') ||
        n.contains('avena')) {
      return 'lb';
    }
    return 'unidad';
  }

  static String _titleCaseFoodName(String value) {
    var clean = _repairFoodMojibake(
      value,
    ).replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.isEmpty) return clean;
    const canonical = {
      'atún': 'Tuna (Atún)',
      'avena (oatmeal)': 'Avena',
      'paleta (lollipop)': 'Paleta',
      'sardinas (sardines)': 'Sardinas',
      'ají cubanel': 'Ají Cubanela',
      'plátanos verdes': 'Plátano Verde',
      'plátanos maduros': 'Plátano Maduro',
      'queso para freír': 'Queso de Freír',
      'champáña': 'Champaña',
      'ketchup': 'Kétchup',
    };
    final canonicalName = canonical[clean.toLowerCase()];
    if (canonicalName != null) return canonicalName;
    if (clean.toLowerCase() == 'tuna (atún)') return 'Tuna (Atún)';
    const small = {'de', 'del', 'la', 'el', 'y', 'en', 'con', 'sin', 'al'};
    final parts = clean.split(' ').where((e) => e.isNotEmpty).toList();
    return parts
        .asMap()
        .entries
        .map((entry) {
          final i = entry.key;
          final word = entry.value;
          if (word.length == 1) return word.toUpperCase();
          final hasWrap = word.startsWith('(') && word.endsWith(')');
          final core = hasWrap ? word.substring(1, word.length - 1) : word;
          final lower = core.toLowerCase();
          String titled;
          if (i > 0 && small.contains(lower)) {
            titled = lower;
          } else {
            titled = lower[0].toUpperCase() + lower.substring(1);
          }
          return hasWrap ? '($titled)' : titled;
        })
        .join(' ');
  }

  static String? resolveSeedImageAsset(String name) {
    try {
      final direct = _seedIngredientImageAsset(name);
      if (direct != null && direct.isNotEmpty) return direct;
      final normalized = _normalizeFoodLookupKey(name);
      final fromCatalog = _normalizedSeedImageByName[normalized];
      if (fromCatalog != null && fromCatalog.isNotEmpty) return fromCatalog;
      if (normalized.endsWith('es')) {
        final s =
            _normalizedSeedImageByName[normalized.substring(
              0,
              normalized.length - 2,
            )];
        if (s != null) return s;
      }
      if (normalized.endsWith('s')) {
        final s =
            _normalizedSeedImageByName[normalized.substring(
              0,
              normalized.length - 1,
            )];
        if (s != null) return s;
      }
    } catch (_) {}
    return null;
  }

  static Map<String, String>? _seedFoodMeta(String name) {
    final key = name.trim().toLowerCase();
    for (final item in _seedFoodCatalog) {
      if ((item['name'] ?? '').toLowerCase() == key) return item;
    }
    final normalized = _normalizeFoodLookupKey(name);
    for (final item in _seedFoodCatalog) {
      if (_normalizeFoodLookupKey(item['name'] ?? '') == normalized) {
        return item;
      }
    }
    return null;
  }

  static String _categoryFor(String name) {
    final clean = name.toLowerCase();
    if (['pollo', 'res', 'cerdo', 'longaniza', 'molleja de pollo'].contains(clean)) {
      return 'carnes';
    }
    if (['leche', 'queso', 'mantequilla'].contains(clean)) {
      return 'lácteos';
    }
    if (['arroz', 'habichuelas', 'guandules', 'maíz', 'habas', 'trigo']
        .contains(clean)) {
      return 'granos';
    }
    if (['canela', 'orégano', 'pimienta', 'sal', 'nuez moscada', 'clavo dulce']
        .contains(clean)) {
      return 'especias';
    }
    return 'víveres';
  }

  Future<void> close() async {
    if (!_allowClose) {
      throw StateError(
        'The shared application database can only be closed for maintenance.',
      );
    }
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
    _seededThisSession = false;
  }

  Future<String> get databaseFilePath async {
    final path = _databaseFilePath;
    if (path != null) return path;
    if (testDatabase != null) {
      throw StateError('A test database does not have an app database file.');
    }
    final directory = await getApplicationDocumentsDirectory();
    final resolvedPath = p.join(directory.path, 'alacena.db');
    _databaseFilePath = resolvedPath;
    return resolvedPath;
  }

  Future<void> copyConsistentSnapshot(String destinationPath) async {
    await withDatabase((db) async {
      final versionRows = await db.rawQuery(
        'SELECT sqlite_version() AS version',
      );
      final version = versionRows.single['version']! as String;
      if (_sqliteVersionAtLeast(version, 3, 27, 0)) {
        await db.execute('VACUUM INTO ?', [destinationPath]);
        return;
      }
      await db.rawQuery('PRAGMA wal_checkpoint(TRUNCATE)');
      await File(await databaseFilePath).copy(destinationPath);
    });
  }

  static bool _sqliteVersionAtLeast(
    String version,
    int major,
    int minor,
    int patch,
  ) {
    final parts = version.split('.').map(int.parse).toList();
    if (parts.length != 3) {
      throw FormatException('Unsupported SQLite version: $version');
    }
    if (parts[0] != major) return parts[0] > major;
    if (parts[1] != minor) return parts[1] > minor;
    return parts[2] >= patch;
  }

  Future<Database> openReadOnlyDatabase(String path) =>
      _databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(readOnly: true, singleInstance: false),
      );
  Future<Database> openWritableDatabase(String path) =>
      _databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: schemaVersion,
          singleInstance: false,
          onUpgrade: _upgradeSchema,
        ),
      );
  Future<void> replaceDatabaseWith(File stagedDatabase) => withMaintenance(
    () async {
      final destination = File(await databaseFilePath);
      final rollback = File('${destination.path}.restore-rollback');
      await _closeForMaintenance();
      try {
        for (final suffix in ['-wal', '-shm']) {
          final sidecar = File('${destination.path}$suffix');
          if (await sidecar.exists()) await sidecar.delete();
        }
        if (await rollback.exists()) await rollback.delete();
        if (await destination.exists()) await destination.rename(rollback.path);
        await stagedDatabase.copy(destination.path);
        final check = await openReadOnlyDatabase(destination.path);
        late final List<Map<String, Object?>> result;
        try {
          result = await check.rawQuery('PRAGMA integrity_check');
        } finally {
          await check.close();
        }
        if (result.isEmpty || result.first.values.first != 'ok') {
          throw const FormatException(
            'La base restaurada no superó integrity_check.',
          );
        }
        if (await rollback.exists()) await rollback.delete();
      } catch (_) {
        if (await destination.exists()) await destination.delete();
        if (await rollback.exists()) await rollback.rename(destination.path);
        rethrow;
      } finally {
        await database;
      }
    },
  );
  Future<void> _closeForMaintenance() async {
    final db = _database;
    if (db != null && db.isOpen) await db.close();
    _database = null;
    _seededThisSession = false;
  }
}

class _AsyncMutex {
  Future<void> _tail = Future<void>.value();
  Future<T> synchronized<T>(Future<T> Function() operation) {
    final previous = _tail;
    final release = Completer<void>();
    _tail = release.future;
    return () async {
      await previous;
      try {
        return await operation();
      } finally {
        release.complete();
      }
    }();
  }
}
