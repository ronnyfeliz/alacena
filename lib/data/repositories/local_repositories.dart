import 'dart:convert';

import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../domain/models.dart';
import '../../domain/repositories/repositories.dart';
import '../../domain/validation/input_validation.dart';
import '../../domain/validation/recipe_validation.dart';
import '../database/app_database.dart';
import '../logging/local_error_logger.dart';

String _timestampAfter(String? previous, String now) {
  final previousTime = previous == null ? null : DateTime.tryParse(previous);
  final currentTime = DateTime.parse(now);
  if (previousTime != null && !currentTime.isAfter(previousTime)) {
    return previousTime.add(const Duration(microseconds: 1)).toIso8601String();
  }
  return now;
}


String _normalizeLookup(String value) {
  var key = value.trim().toLowerCase();
  const replacements = {'á':'a','é':'e','í':'i','ó':'o','ú':'u','ü':'u','ñ':'n'};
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

class _IngredientImageIndex {
  _IngredientImageIndex(this.byId, this.byName);
  final Map<String, MapEntry<String, String?>> byId; // id -> (id,image)
  final Map<String, MapEntry<String, String?>> byName; // normalized name/alias -> (id,image)

  MapEntry<String, String?>? lookup({String? id, required String name}) {
    if (id != null && id.isNotEmpty) {
      final byIdHit = byId[id];
      if (byIdHit != null) return byIdHit;
    }
    final n = _normalizeLookup(name);
    final direct = byName[n];
    if (direct != null) return direct;
    if (n.endsWith('es')) return byName[n.substring(0, n.length - 2)];
    if (n.endsWith('s')) return byName[n.substring(0, n.length - 1)];
    // common aliases
    const aliases = {
      'arroz': 'arroz blanco',
      'azucar morena': 'azucar',
      'azucar blanca': 'azucar',
      'guineo': 'banana',
      'platano': 'platano verde',
      'aguacate': 'aguacate',
    };
    final mapped = aliases[n];
    if (mapped != null) return byName[_normalizeLookup(mapped)];
    return null;
  }
}

Future<_IngredientImageIndex> _loadIngredientImageIndex(DatabaseExecutor db) async {
  final rows = await db.query(
    'ingredients',
    columns: ['id', 'name', 'image_asset'],
    where: 'deleted_at IS NULL',
  );
  final aliasRows = await db.query(
    'ingredient_aliases',
    columns: ['ingredient_id', 'alias'],
    where: 'deleted_at IS NULL',
  );
  final byId = <String, MapEntry<String, String?>>{};
  final byName = <String, MapEntry<String, String?>>{};
  for (final row in rows) {
    final id = row['id']! as String;
    final name = row['name']! as String;
    final img = row['image_asset'] as String?;
    final entry = MapEntry(id, img);
    byId[id] = entry;
    byName[_normalizeLookup(name)] = entry;
  }
  for (final row in aliasRows) {
    final id = row['ingredient_id'] as String?;
    final alias = row['alias'] as String?;
    if (id == null || alias == null) continue;
    final entry = byId[id];
    if (entry != null) byName[_normalizeLookup(alias)] = entry;
  }
  return _IngredientImageIndex(byId, byName);
}

String? _resolveItemImage(Map<String, Object?> row, String? joinedImageAsset, [_IngredientImageIndex? index]) {
  final direct = joinedImageAsset ?? row['image_asset'] as String?;
  if (direct != null && direct.isNotEmpty) return direct;
  final name = (row['name'] as String?) ?? '';
  final id = row['ingredient_id'] as String?;
  if (index != null) {
    final hit = index.lookup(id: id, name: name);
    final img = hit?.value;
    if (img != null && img.isNotEmpty) return img;
  }
  if (name.trim().isEmpty) return null;
  return AppDatabase.resolveSeedImageAsset(name);
}
class LocalPantryRepository implements PantryRepository {
  LocalPantryRepository(this._database);
  final AppDatabase _database;
  static const _uuid = Uuid();

  @override
  Future<List<PantryItem>> getAll() => _database.withDatabase((db) async {
    final rows = await db.rawQuery('''
      SELECT p.*, i.image_asset AS joined_image_asset
      FROM pantry_items p
      LEFT JOIN ingredients i ON i.id = p.ingredient_id AND i.deleted_at IS NULL
      WHERE p.deleted_at IS NULL
      ORDER BY p.name COLLATE NOCASE
    ''');
    _IngredientImageIndex? index;
    try {
      final needsIndex = rows.any((r) =>
          (r['joined_image_asset'] as String?)?.isNotEmpty != true ||
          ((r['ingredient_id'] as String?)?.isEmpty ?? true));
      if (needsIndex) index = await _loadIngredientImageIndex(db);
    } catch (e, st) { await LocalErrorLogger.record(e, st); }
    final now = DateTime.now().toUtc().toIso8601String();
    final result = <PantryItem>[];
    final batch = db.batch();
    var hasPendingUpdates = false;
    for (final row in rows) {
      try {
        final map = Map<String, Object?>.from(row);
        final hit = index?.lookup(id: map['ingredient_id'] as String?, name: (map['name'] as String?) ?? '');
        if (hit != null) {
          if ((map['ingredient_id'] as String?)?.isNotEmpty != true) {
            map['ingredient_id'] = hit.key;
            batch.update(
              'pantry_items',
              {'ingredient_id': hit.key, 'updated_at': now},
              where: 'id = ?',
              whereArgs: [map['id']],
            );
            hasPendingUpdates = true;
          }
          map['image_asset'] = (row['joined_image_asset'] as String?)?.isNotEmpty == true ? row['joined_image_asset'] : hit.value;
        } else {
          map['image_asset'] = _resolveItemImage(map, row['joined_image_asset'] as String?, index);
        }
        result.add(PantryItem.fromMap(map));
      } catch (e, st) { await LocalErrorLogger.record(e, st); }
    }
    if (hasPendingUpdates) {
      try {
        await batch.commit(noResult: true);
      } catch (e, st) {
        await LocalErrorLogger.record(e, st);
      }
    }
    return result;
  });

  @override
  Future<void> save(PantryItem item) {
    final isExistingZeroUpdate =
        item.id.trim().isNotEmpty && (item.quantity ?? -1) == 0;
    final rawUnit = item.unit?.trim();
    final effectiveUnit =
        (isExistingZeroUpdate && (rawUnit == null || rawUnit.isEmpty))
        ? 'unidad'
        : item.unit;
    final validation = validatePantryInput(
      name: item.name,
      category: item.category,
      quantity: item.quantity,
      unit: effectiveUnit,
      expiresAt: item.expiresAt,
      allowZeroQuantity: isExistingZeroUpdate,
      enforceCompatibleUnit: !isExistingZeroUpdate,
    );
    if (validation.hasError) throw InputValidationException(validation);
    final noteValidation = validateNote(item.note);
    if (noteValidation.hasError) throw InputValidationException(noteValidation);
    final cleanName = sanitizeName(item.name);
    final cleanNote = normalizeNote(item.note);
    final persistedUnit = normalizeUnit(effectiveUnit!);
    return _database.withDatabase((db) async {
      final now = DateTime.now().toUtc().toIso8601String();
      final id = item.id.isEmpty ? _uuid.v4() : item.id;
      final existing = item.id.isEmpty
          ? const <Map<String, Object?>>[]
          : await db.query(
              'pantry_items',
              columns: ['created_at', 'updated_at'],
              where: 'id = ?',
              whereArgs: [id],
              limit: 1,
            );
      final updatedAt = _timestampAfter(
        existing.isEmpty ? null : existing.first['updated_at'] as String?,
        now,
      );
      final values = <String, Object?>{
        'ingredient_id': item.ingredientId,
        'name': cleanName,
        'category': item.category,
        'quantity': item.quantity,
        'unit': persistedUnit,
        'location': item.location,
        'expires_at': item.expiresAt?.toUtc().toIso8601String(),
        'photo_path': item.photoPath,
        'note': cleanNote,
        'is_assumed': item.isAssumed ? 1 : 0,
        'updated_at': updatedAt,
        'deleted_at': null,
      };
      if (existing.isEmpty) {
        await db.insert('pantry_items', {
          'id': id,
          ...values,
          'created_at': now,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      } else {
        await db.update(
          'pantry_items',
          values,
          where: 'id = ?',
          whereArgs: [id],
        );
      }
    });
  }

  @override
  Future<void> delete(String id) => _database.withDatabase((db) async {
    final now = DateTime.now().toUtc().toIso8601String();
    final rows = await db.query(
      'pantry_items',
      columns: ['updated_at'],
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return;
    await db.update(
      'pantry_items',
      {
        'deleted_at': now,
        'updated_at': _timestampAfter(
          rows.single['updated_at'] as String?,
          now,
        ),
      },
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [id],
    );
  });

  @override
  Future<void> restoreDeleted(String id) => _database.withDatabase((db) async {
    final now = DateTime.now().toUtc().toIso8601String();
    final rows = await db.query(
      'pantry_items',
      columns: ['updated_at'],
      where: 'id = ? AND deleted_at IS NOT NULL',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return;
    await db.update(
      'pantry_items',
      {
        'deleted_at': null,
        'updated_at': _timestampAfter(
          rows.single['updated_at'] as String?,
          now,
        ),
      },
      where: 'id = ? AND deleted_at IS NOT NULL',
      whereArgs: [id],
    );
  });
}

class LocalShoppingRepository implements ShoppingRepository {
  LocalShoppingRepository(this._database);
  final AppDatabase _database;
  static const _uuid = Uuid();

  @override
  Future<List<ShoppingItem>> getAll() => _database.withDatabase((db) async {
    final rows = await db.rawQuery('''
      SELECT s.*, i.image_asset AS joined_image_asset
      FROM shopping_items s
      LEFT JOIN ingredients i ON i.id = s.ingredient_id AND i.deleted_at IS NULL
      WHERE s.deleted_at IS NULL
      ORDER BY s.name COLLATE NOCASE
    ''');
    _IngredientImageIndex? index;
    try {
      final needsIndex = rows.any((r) =>
          (r['joined_image_asset'] as String?)?.isNotEmpty != true ||
          ((r['ingredient_id'] as String?)?.isEmpty ?? true));
      if (needsIndex) index = await _loadIngredientImageIndex(db);
    } catch (e, st) { await LocalErrorLogger.record(e, st); }
    final now = DateTime.now().toUtc().toIso8601String();
    final result = <ShoppingItem>[];
    final batch = db.batch();
    var hasPendingUpdates = false;
    for (final row in rows) {
      try {
        final map = Map<String, Object?>.from(row);
        final hit = index?.lookup(id: map['ingredient_id'] as String?, name: (map['name'] as String?) ?? '');
        if (hit != null) {
          if ((map['ingredient_id'] as String?)?.isNotEmpty != true) {
            map['ingredient_id'] = hit.key;
            batch.update(
              'shopping_items',
              {'ingredient_id': hit.key, 'updated_at': now},
              where: 'id = ?',
              whereArgs: [map['id']],
            );
            hasPendingUpdates = true;
          }
          map['image_asset'] = (row['joined_image_asset'] as String?)?.isNotEmpty == true ? row['joined_image_asset'] : hit.value;
        } else {
          map['image_asset'] = _resolveItemImage(map, row['joined_image_asset'] as String?, index);
        }
        result.add(ShoppingItem.fromMap(map));
      } catch (e, st) { await LocalErrorLogger.record(e, st); }
    }
    if (hasPendingUpdates) {
      try {
        await batch.commit(noResult: true);
      } catch (e, st) {
        await LocalErrorLogger.record(e, st);
      }
    }
    return result;
  });

  @override
  Future<void> add(ShoppingItem item) {
    final validation = validateShoppingInput(
      name: item.name,
      quantity: item.quantity,
      unit: item.unit,
    );
    if (validation.hasError) throw InputValidationException(validation);
    final noteValidation = validateNote(item.note);
    if (noteValidation.hasError) throw InputValidationException(noteValidation);
    final cleanName = sanitizeName(item.name);
    final cleanNote = normalizeNote(item.note);
    return _database.withDatabase((db) async {
      final now = DateTime.now().toUtc().toIso8601String();
      await db.insert('shopping_items', {
        'id': item.id.isEmpty ? _uuid.v4() : item.id,
        'ingredient_id': item.ingredientId,
        'name': cleanName,
        'quantity': item.quantity,
        'unit': normalizeUnit(item.unit!),
        'photo_path': item.photoPath,
        'note': cleanNote,
        'created_at': now,
        'updated_at': now,
      });
    });
  }

  @override
  Future<void> update(ShoppingItem item) {
    final validation = validateShoppingInput(
      name: item.name,
      quantity: item.quantity,
      unit: item.unit,
    );
    if (validation.hasError) throw InputValidationException(validation);
    final noteValidation = validateNote(item.note);
    if (noteValidation.hasError) throw InputValidationException(noteValidation);
    final cleanName = sanitizeName(item.name);
    final cleanNote = normalizeNote(item.note);
    return _database.withDatabase((db) async {
      final now = DateTime.now().toUtc().toIso8601String();
      await db.update(
        'shopping_items',
        {
          'ingredient_id': item.ingredientId,
          'name': cleanName,
          'quantity': item.quantity,
          'unit': normalizeUnit(item.unit!),
          'photo_path': item.photoPath,
          'note': cleanNote,
          'updated_at': now,
        },
        where: 'id = ? AND deleted_at IS NULL',
        whereArgs: [item.id],
      );
    });
  }

  static double _roundQuantity(double value) => (value * 1000).round() / 1000.0;

  static String _formatQuantityInput(double value, String unit) {
    final rounded = _roundQuantity(value);
    if ((rounded - rounded.roundToDouble()).abs() < 1e-6) {
      return rounded.round().toString();
    }
    final formatted = rounded.toStringAsFixed(3).replaceFirst(
      RegExp(r'\.?0+$'),
      '',
    );
    return formatted;
  }

  Future<String> _resolveIngredientCategory(
    DatabaseExecutor db, {
    String? ingredientId,
    required String itemName,
    String? fallback,
  }) async {
    if (ingredientId != null && ingredientId.trim().isNotEmpty) {
      final rows = await db.query(
        'ingredients',
        columns: const ['category'],
        where: 'id = ? AND deleted_at IS NULL',
        whereArgs: [ingredientId],
        limit: 1,
      );
      final category = (rows.firstOrNull?['category'] as String?)?.trim();
      if (category != null && category.isNotEmpty) return category;
    }
    final normalizedName = sanitizeName(itemName).toLowerCase();
    if (normalizedName.isNotEmpty) {
      final rows = await db.query(
        'ingredients',
        columns: const ['category'],
        where: 'LOWER(name) = ? AND deleted_at IS NULL',
        whereArgs: [normalizedName],
        limit: 1,
      );
      final category = (rows.firstOrNull?['category'] as String?)?.trim();
      if (category != null && category.isNotEmpty) return category;
    }
    final cleanFallback = fallback?.trim();
    if (cleanFallback != null && cleanFallback.isNotEmpty) {
      return cleanFallback;
    }
    return 'otros';
  }

  @override
  Future<String?> markBought(String id) => _database.withDatabase((db) async {
    final now = DateTime.now().toUtc().toIso8601String();
    return db.transaction((txn) async {
      final rows = await txn.query(
        'shopping_items',
        where: 'id = ? AND deleted_at IS NULL',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      final item = ShoppingItem.fromMap(rows.first);
      final rawAdded = (item.quantity ?? 1) <= 0 ? 1.0 : (item.quantity ?? 1);
      final quantityAdded = _roundQuantity(rawAdded);
      final normalizedRawUnit = normalizeUnit(item.unit ?? 'unidad');
      final unit = supportedUnits.contains(normalizedRawUnit)
          ? normalizedRawUnit
          : 'unidad';
      final pantryRows = await txn.query(
        'pantry_items',
        where: 'deleted_at IS NULL',
        orderBy: 'created_at',
      );
      final pantryItem = pantryRows
          .map(PantryItem.fromMap)
          .where(
            (existing) =>
                normalizeUnit(existing.unit ?? 'unidad') == unit &&
                ((item.ingredientId != null &&
                        item.ingredientId == existing.ingredientId) ||
                    sanitizeName(existing.name).toLowerCase() ==
                        sanitizeName(item.name).toLowerCase()),
          )
          .firstOrNull;
      final resolvedCategory = await _resolveIngredientCategory(
        txn,
        ingredientId: item.ingredientId,
        itemName: item.name,
        fallback: pantryItem?.category,
      );
      final pantryCreated = pantryItem == null;
      final pantryItemId = pantryItem?.id ?? _uuid.v4();
      var purchaseAt = _timestampAfter(
        rows.first['updated_at'] as String?,
        now,
      );
      if (pantryItem != null) {
        purchaseAt = _timestampAfter(
          pantryRows.firstWhere(
                (row) => row['id'] == pantryItem.id,
              )['updated_at']
              as String?,
          purchaseAt,
        );
      }
      if (pantryItem == null) {
        final addedValidation = validateQuantity(
          _formatQuantityInput(quantityAdded, unit),
          unit: unit,
        );
        final persistedAdded = addedValidation.hasError
            ? quantityAdded.ceil().toDouble().clamp(1.0, 999999.0)
            : quantityAdded;
        await txn.insert('pantry_items', {
          'id': pantryItemId,
          'ingredient_id': item.ingredientId,
          'name': item.name,
          'category': resolvedCategory,
          'quantity': persistedAdded,
          'unit': unit,
          'photo_path': item.photoPath,
          'note': normalizeNote(item.note),
          'is_assumed': 0,
          'created_at': purchaseAt,
          'updated_at': purchaseAt,
        });
      } else {
        final rawCombined = _roundQuantity(
          (pantryItem.quantity ?? 0) + quantityAdded,
        );
        final combinedFormatted = _formatQuantityInput(rawCombined, unit);
        final validation = validateQuantity(
          combinedFormatted,
          unit: unit,
        );
        if (validation.hasError) throw InputValidationException(validation);
        final persistedCombined = double.parse(combinedFormatted);
        await txn.update(
          'pantry_items',
          {'quantity': persistedCombined, 'updated_at': purchaseAt},
          where: 'id = ? AND deleted_at IS NULL',
          whereArgs: [pantryItem.id],
        );
      }
      final historyId = _uuid.v4();
      await txn.insert('purchase_history', {
        'id': historyId,
        'product': item.name,
        'quantity': quantityAdded,
        'unit': unit,
        'presentation': null,
        'category': resolvedCategory,
        'note': normalizeNote(item.note),
        'purchased_at': purchaseAt,
        'price_cents': null,
        'currency': 'DOP',
        'shopping_item_id': id,
        'pantry_item_id': pantryItemId,
        'pantry_created': pantryCreated ? 1 : 0,
        'quantity_added': quantityAdded,
        'pantry_updated_at': purchaseAt,
        'created_at': purchaseAt,
        'updated_at': purchaseAt,
      });
      await txn.update(
        'shopping_items',
        {'deleted_at': purchaseAt, 'updated_at': purchaseAt},
        where: 'id = ?',
        whereArgs: [id],
      );
      return historyId;
    });
  });

  @override
  Future<void> delete(String id) => _database.withDatabase((db) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await db.update(
      'shopping_items',
      {'deleted_at': now, 'updated_at': now},
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [id],
    );
  });

  @override
  Future<void> restoreDeleted(String id) => _database.withDatabase((db) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await db.update(
      'shopping_items',
      {'deleted_at': null, 'updated_at': now},
      where: 'id = ? AND deleted_at IS NOT NULL',
      whereArgs: [id],
    );
  });
}

class LocalPurchaseHistoryRepository implements PurchaseHistoryRepository {
  LocalPurchaseHistoryRepository(this._database);
  final AppDatabase _database;

  @override
  Future<List<PurchaseHistoryEntry>> getAll() =>
      _database.withDatabase((db) async {
        final rows = await db.query(
          'purchase_history',
          where: 'deleted_at IS NULL',
          orderBy: 'purchased_at DESC',
        );
        return rows.map(PurchaseHistoryEntry.fromMap).toList();
      });

  @override
  Future<void> reversePurchase(String id) => _database.withDatabase((db) async {
    await db.transaction((txn) async {
      final historyRows = await txn.query(
        'purchase_history',
        where: 'id = ? AND deleted_at IS NULL',
        whereArgs: [id],
        limit: 1,
      );
      if (historyRows.isEmpty) throw const PurchaseReversalConflict();
      final history = PurchaseHistoryEntry.fromMap(historyRows.single);
      final shoppingRows = await txn.query(
        'shopping_items',
        where: 'id = ?',
        whereArgs: [history.shoppingItemId],
        limit: 1,
      );
      final pantryRows = await txn.query(
        'pantry_items',
        where: 'id = ? AND deleted_at IS NULL',
        whereArgs: [history.pantryItemId],
        limit: 1,
      );
      if (shoppingRows.isEmpty ||
          shoppingRows.single['deleted_at'] == null ||
          pantryRows.isEmpty ||
          pantryRows.single['updated_at'] != history.pantryUpdatedAt) {
        throw const PurchaseReversalConflict();
      }

      final now = DateTime.now().toUtc().toIso8601String();
      if (history.pantryCreated) {
        await txn.update(
          'pantry_items',
          {'deleted_at': now, 'updated_at': now},
          where: 'id = ? AND deleted_at IS NULL',
          whereArgs: [history.pantryItemId],
        );
      } else {
        final currentQuantity =
            (pantryRows.single['quantity'] as num?)?.toDouble() ?? 0;
        if (currentQuantity < history.quantityAdded) {
          throw const PurchaseReversalConflict();
        }
        final remainingQuantity = LocalShoppingRepository._roundQuantity(
          currentQuantity - history.quantityAdded,
        );
        if (remainingQuantity <= 1e-6) {
          await txn.update(
            'pantry_items',
            {'deleted_at': now, 'updated_at': now},
            where: 'id = ? AND deleted_at IS NULL',
            whereArgs: [history.pantryItemId],
          );
        } else {
          final formattedRemaining =
              LocalShoppingRepository._formatQuantityInput(
                remainingQuantity,
                history.unit.isEmpty ? 'unidad' : history.unit,
              );
          await txn.update(
            'pantry_items',
            {
              'quantity': double.parse(formattedRemaining),
              'updated_at': now,
            },
            where: 'id = ? AND deleted_at IS NULL',
            whereArgs: [history.pantryItemId],
          );
        }
      }
      await txn.update(
        'shopping_items',
        {'deleted_at': null, 'updated_at': now},
        where: 'id = ? AND deleted_at IS NOT NULL',
        whereArgs: [history.shoppingItemId],
      );
      await txn.update(
        'purchase_history',
        {'deleted_at': now, 'updated_at': now},
        where: 'id = ? AND deleted_at IS NULL',
        whereArgs: [history.id],
      );
    });
  });

  @override
  Future<void> delete(String id) => _database.withDatabase((db) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await db.update(
      'purchase_history',
      {'deleted_at': now, 'updated_at': now},
      where: 'id = ? AND deleted_at IS NULL',
      whereArgs: [id],
    );
  });

  @override
  Future<void> clearAll() => _database.withDatabase((db) async {
    final now = DateTime.now().toUtc().toIso8601String();
    await db.update(
      'purchase_history',
      {'deleted_at': now, 'updated_at': now},
      where: 'deleted_at IS NULL',
    );
  });
}

class LocalDishRepository implements DishRepository {
  LocalDishRepository(this._database);
  final AppDatabase _database;
  static const _uuid = Uuid();

  @override
  Future<List<Dish>> getAll() async {
    await _database.ensureSeeded();
    return _database.withDatabase((db) async {
      final rows = await db.query('dishes', where: 'deleted_at IS NULL');
      final allIngredientRows = await db.rawQuery('''
        SELECT dish_ingredients.dish_id,
          ingredients.id AS ingredient_id,
          COALESCE(dish_ingredients.display_name, ingredients.name) AS name,
          dish_ingredients.amount, dish_ingredients.unit,
          dish_ingredients.base_amount, dish_ingredients.base_unit,
          dish_ingredients.optional, dish_ingredients.at_taste,
          dish_ingredients.note
        FROM dish_ingredients
        JOIN ingredients ON ingredients.id = dish_ingredients.ingredient_id
        WHERE dish_ingredients.deleted_at IS NULL
          AND ingredients.deleted_at IS NULL
        ORDER BY dish_ingredients.dish_id, dish_ingredients.position
      ''');
      final ingredientsByDish = <String, List<DishIngredient>>{};
      for (final ingRow in allIngredientRows) {
        final dishId = ingRow['dish_id']! as String;
        ingredientsByDish
            .putIfAbsent(dishId, () => <DishIngredient>[])
            .add(
              DishIngredient(
                ingredientId: ingRow['ingredient_id']! as String,
                name: ingRow['name']! as String,
                amount: (ingRow['amount'] as num?)?.toDouble(),
                unit: ingRow['unit'] as String?,
                baseAmount: (ingRow['base_amount'] as num?)?.toDouble(),
                baseUnit: ingRow['base_unit'] as String?,
                optional: (ingRow['optional'] as int? ?? 0) == 1,
                atTaste: (ingRow['at_taste'] as int? ?? 0) == 1,
                note: ingRow['note'] as String?,
              ),
            );
      }
      final dishes = <Dish>[];
      for (final row in rows) {
        final dishId = row['id']! as String;
        final content = jsonDecode(row['translations_json']! as String);
        final mealTypes = jsonDecode(row['meal_types'] as String? ?? '[]');
        dishes.add(
          Dish(
            id: dishId,
            name: row['name']! as String,
            meal: mealTypes is List && mealTypes.isNotEmpty
                ? mealTypes.first as String
                : row['meal']! as String,
            mealTypes: mealTypes is List
                ? mealTypes.cast<String>()
                : [row['meal']! as String],
            source: row['source'] as String? ?? 'seed',
            category: row['category'] as String?,
            imageSource: row['image_source'] as String?,
            imageUrl: row['image_url'] as String?,
            description: row['description'] as String? ?? '',
            image: row['image_asset'] as String? ?? row['image'] as String?,
            photoPath: row['photo_path'] as String?,
            servings: row['servings'] as int?,
            prepMinutes: row['prep_minutes'] as int?,
            cookMinutes: row['cook_minutes'] as int?,
            difficulty: row['difficulty'] as String?,
            note: row['note'] as String?,
            isFavorite: (row['is_favorite'] as int? ?? 0) == 1,
            content: content is Map<String, Object?>
                ? content.map(
                    (key, value) =>
                        MapEntry(key, value! as Map<String, Object?>),
                  )
                : const {},
            ingredients: ingredientsByDish[dishId] ?? const [],
            steps: (jsonDecode(row['steps_json']! as String) as List<Object?>)
                .cast<String>(),
          ),
        );
      }
      return dishes;
    });
  }

  @override
  Future<List<CatalogIngredient>> getIngredientCatalog() async {
    await _database.ensureSeeded();
    return _database.withDatabase((db) async {
      final rows = await db.query(
        'ingredients',
        where: 'deleted_at IS NULL',
        orderBy: 'name COLLATE NOCASE',
      );
      final allAliasRows = await db.query(
        'ingredient_aliases',
        columns: ['ingredient_id', 'alias'],
        where: 'deleted_at IS NULL',
      );
      final aliasesByIngredient = <String, List<String>>{};
      for (final aliasRow in allAliasRows) {
        final ingId = aliasRow['ingredient_id'] as String?;
        final alias = aliasRow['alias'] as String?;
        if (ingId == null || alias == null) continue;
        aliasesByIngredient.putIfAbsent(ingId, () => <String>[]).add(alias);
      }
      return [
        for (final row in rows)
          CatalogIngredient(
            id: row['id']! as String,
            name: row['name']! as String,
            category: row['category']! as String,
            defaultUnit: row['default_unit'] as String? ?? 'unidad',
            source: row['source'] as String? ?? 'seed',
            aliases: aliasesByIngredient[row['id']! as String] ?? const [],
            translations: _decodeTranslations(
              row['translations_json'] as String? ?? '{}',
            ),
            imageAsset: row['image_asset'] as String?,
          ),
      ];
    });
  }

  @override
  Future<List<CatalogIngredient>> findIngredientMatches(String query) async {
    final normalized = _normalizeIngredientName(query);
    if (normalized.isEmpty) return const [];
    final catalog = await getIngredientCatalog();
    return catalog
        .where(
          (ingredient) =>
              _normalizeIngredientName(ingredient.name).contains(normalized) ||
              ingredient.translations.values.any(
                (name) => _normalizeIngredientName(name).contains(normalized),
              ) ||
              ingredient.aliases.any(
                (alias) => _normalizeIngredientName(alias).contains(normalized),
              ),
        )
        .take(8)
        .toList();
  }

  @override
  Future<List<CatalogIngredient>> findSimilarIngredients(String query) async {
    final normalized = _normalizeIngredientName(query);
    if (normalized.length < 3) return const [];
    final catalog = await getIngredientCatalog();
    final scored = <({CatalogIngredient ingredient, int distance})>[];
    for (final ingredient in catalog) {
      final candidates = [
        ingredient.name,
        ...ingredient.translations.values,
        ...ingredient.aliases,
      ].map(_normalizeIngredientName);
      final distance = candidates
          .map((candidate) => _editDistance(normalized, candidate))
          .reduce((a, b) => a < b ? a : b);
      final threshold = normalized.length < 6 ? 1 : 2;
      if (distance <= threshold) {
        scored.add((ingredient: ingredient, distance: distance));
      }
    }
    scored.sort((a, b) => a.distance.compareTo(b.distance));
    return scored.take(3).map((match) => match.ingredient).toList();
  }

  @override
  Future<CatalogIngredient> createUserIngredient({
    required String name,
    required String category,
    required String defaultUnit,
    List<String> aliases = const [],
  }) async {
    final cleanName = sanitizeName(name);
    if (validateName(cleanName).hasError ||
        !supportedUnits.contains(defaultUnit) ||
        !const {
          'víveres',
          'carnes',
          'lácteos',
          'granos',
          'especias',
          'condimentos',
          'bebidas',
          'limpieza',
          'otros',
        }.contains(category)) {
      throw ArgumentError('Invalid ingredient details.');
    }
    return _database.withDatabase((db) async {
      final normalized = _normalizeIngredientName(cleanName);
      final allRows = await db.query(
        'ingredients',
        where: 'deleted_at IS NULL',
      );
      for (final row in allRows) {
        if (_normalizeIngredientName(row['name']! as String) == normalized) {
          return CatalogIngredient(
            id: row['id']! as String,
            name: row['name']! as String,
            category: row['category']! as String,
            defaultUnit: row['default_unit'] as String? ?? 'unidad',
            source: row['source'] as String? ?? 'seed',
          );
        }
      }
      final id = _uuid.v4();
      final now = DateTime.now().toUtc().toIso8601String();
      await db.transaction((txn) async {
        await txn.insert('ingredients', {
          'id': id,
          'name': cleanName,
          'category': category,
          'source': 'user',
          'default_unit': defaultUnit,
          'translations_json': '{}',
          'created_at': now,
          'updated_at': now,
        });
        for (final alias in aliases) {
          final cleanAlias = sanitizeName(alias);
          if (cleanAlias.isEmpty ||
              _normalizeIngredientName(cleanAlias) == normalized) {
            continue;
          }
          await txn.insert('ingredient_aliases', {
            'id': _uuid.v4(),
            'ingredient_id': id,
            'alias': cleanAlias,
            'created_at': now,
            'updated_at': now,
          });
        }
      });
      return CatalogIngredient(
        id: id,
        name: cleanName,
        category: category,
        defaultUnit: defaultUnit,
        source: 'user',
        aliases: aliases,
        translations: const {},
      );
    });
  }

  @override
  Future<void> saveUserRecipe(Dish recipe) async {
    if (!recipe.isUserRecipe) {
      throw StateError('Seed recipes are read-only.');
    }
    final cleanName = sanitizeName(recipe.name);
    if (validateRecipeName(cleanName) != null ||
        validateRecipeDescription(recipe.description) != null ||
        validateRecipeNote(recipe.note ?? '') != null ||
        recipe.ingredients.isEmpty ||
        recipe.ingredients.length > 60 ||
        recipe.steps.isEmpty ||
        recipe.steps.length > 50 ||
        recipe.steps.any((step) => validateRecipeStep(step) != null) ||
        (recipe.servings != null &&
            validateRecipeServings('${recipe.servings}') != null) ||
        (recipe.prepMinutes != null &&
            validateRecipeTime('${recipe.prepMinutes}') != null) ||
        (recipe.cookMinutes != null &&
            validateRecipeTime('${recipe.cookMinutes}') != null) ||
        recipe.mealTypes.isEmpty) {
      throw ArgumentError('Invalid recipe details.');
    }
    final note = normalizeNote(recipe.note);
    return _database.withDatabase((db) async {
      await db.transaction((txn) async {
        final existing = await txn.query(
          'dishes',
          columns: ['source', 'created_at'],
          where: 'id = ?',
          whereArgs: [recipe.id],
          limit: 1,
        );
        if (existing.isNotEmpty && existing.single['source'] != 'user') {
          throw StateError('Seed recipes are read-only.');
        }
        final now = DateTime.now().toUtc().toIso8601String();
        final recipeValues = {
          'id': recipe.id,
          'name': cleanName,
          'meal': recipe.mealTypes.first,
          'meal_types': jsonEncode(recipe.mealTypes),
          'category': recipe.category,
          'description': sanitizeRecipeText(recipe.description),
          'image': null,
          'image_asset': null,
          'photo_path': recipe.photoPath,
          'steps_json': jsonEncode(
            recipe.steps.map(sanitizeRecipeText).toList(),
          ),
          'translations_json': '{}',
          'source': 'user',
          'servings': recipe.servings,
          'prep_minutes': recipe.prepMinutes,
          'cook_minutes': recipe.cookMinutes,
          'difficulty': recipe.difficulty,
          'note': note,
          'is_favorite': recipe.isFavorite ? 1 : 0,
          'updated_at': now,
          'deleted_at': null,
        };
        if (existing.isEmpty) {
          await txn.insert('dishes', {...recipeValues, 'created_at': now});
        } else {
          await txn.update(
            'dishes',
            recipeValues..remove('id'),
            where: 'id = ? AND source = ?',
            whereArgs: [recipe.id, 'user'],
          );
        }
        await txn.update(
          'dish_ingredients',
          {'deleted_at': now, 'updated_at': now},
          where: 'dish_id = ? AND deleted_at IS NULL',
          whereArgs: [recipe.id],
        );
        for (var index = 0; index < recipe.ingredients.length; index++) {
          final ingredient = recipe.ingredients[index];
          final ingredientId = ingredient.ingredientId;
          if (ingredientId == null) {
            throw ArgumentError('Recipe ingredient is not in the catalog.');
          }
          final catalogRows = await txn.query(
            'ingredients',
            columns: ['id'],
            where: 'id = ? AND deleted_at IS NULL',
            whereArgs: [ingredientId],
            limit: 1,
          );
          if (catalogRows.isEmpty) {
            throw ArgumentError('Recipe ingredient is unavailable.');
          }
          await txn.insert('dish_ingredients', {
            'id': _uuid.v4(),
            'dish_id': recipe.id,
            'ingredient_id': ingredientId,
            'amount': ingredient.atTaste ? null : ingredient.amount,
            'unit': ingredient.unit,
            'base_amount': ingredient.baseAmount,
            'base_unit': ingredient.baseUnit,
            'optional': ingredient.optional ? 1 : 0,
            'at_taste': ingredient.atTaste ? 1 : 0,
            'note': normalizeNote(sanitizeRecipeText(ingredient.note ?? '')),
            'display_name': sanitizeRecipeText(ingredient.name),
            'position': index,
            'created_at': now,
            'updated_at': now,
          });
        }
      });
    });
  }

  @override
  Future<void> deleteUserRecipe(String id) =>
      _setUserRecipeDeleted(id, deleted: true);

  @override
  Future<void> restoreUserRecipe(String id) =>
      _setUserRecipeDeleted(id, deleted: false);

  @override
  Future<void> setDishFavorite(String id, bool isFavorite) =>
      _database.withDatabase((db) async {
        final now = DateTime.now().toUtc().toIso8601String();
        await db.update(
          'dishes',
          {'is_favorite': isFavorite ? 1 : 0, 'updated_at': now},
          where: 'id = ? AND deleted_at IS NULL',
          whereArgs: [id],
        );
      });

  Future<void> _setUserRecipeDeleted(String id, {required bool deleted}) =>
      _database.withDatabase((db) async {
        final rows = await db.query(
          'dishes',
          columns: ['source'],
          where: 'id = ?',
          whereArgs: [id],
          limit: 1,
        );
        if (rows.isEmpty || rows.single['source'] != 'user') {
          throw StateError('Seed recipes are read-only.');
        }
        final now = DateTime.now().toUtc().toIso8601String();
        await db.update(
          'dishes',
          {'deleted_at': deleted ? now : null, 'updated_at': now},
          where: 'id = ?',
          whereArgs: [id],
        );
      });

  static String _normalizeIngredientName(String value) {
    var normalized = value
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp('[àáâãäåāăąǎ]'), 'a')
        .replaceAll(RegExp('[çćĉċč]'), 'c')
        .replaceAll(RegExp('[ďđ]'), 'd')
        .replaceAll(RegExp('[èéêëēĕėęě]'), 'e')
        .replaceAll(RegExp('[ìíîïĩīĭįı]'), 'i')
        .replaceAll(RegExp('[ñńņň]'), 'n')
        .replaceAll(RegExp('[òóôõöøōŏő]'), 'o')
        .replaceAll(RegExp('[ŕŗř]'), 'r')
        .replaceAll(RegExp('[śŝşš]'), 's')
        .replaceAll(RegExp('[ţťŧ]'), 't')
        .replaceAll(RegExp('[ùúûüũūŭůűų]'), 'u')
        .replaceAll(RegExp('[ýÿŷ]'), 'y')
        .replaceAll(RegExp('[źżž]'), 'z');
    normalized = normalized.replaceAll(RegExp(r'[\u0300-\u036f]'), '');
    return normalized;
  }

  static Map<String, String> _decodeTranslations(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return const {};
    return decoded.map((locale, name) => MapEntry(locale, name as String));
  }

  static int _editDistance(String first, String second) {
    var previous = List<int>.generate(second.length + 1, (index) => index);
    for (var i = 0; i < first.length; i++) {
      final current = List<int>.filled(second.length + 1, 0)..[0] = i + 1;
      for (var j = 0; j < second.length; j++) {
        current[j + 1] = [
          current[j] + 1,
          previous[j + 1] + 1,
          previous[j] + (first[i] == second[j] ? 0 : 1),
        ].reduce((a, b) => a < b ? a : b);
      }
      previous = current;
    }
    return previous.last;
  }

  @override
  Future<Map<String, String>> getAliases() => _database.withDatabase((
    db,
  ) async {
    final rows = await db.rawQuery('''
      SELECT ingredient_aliases.alias, ingredients.name
      FROM ingredient_aliases
      JOIN ingredients ON ingredients.id = ingredient_aliases.ingredient_id
      WHERE ingredient_aliases.deleted_at IS NULL
    ''');
    return {
      for (final row in rows) row['alias']! as String: row['name']! as String,
    };
  });

  @override
  Future<List<AssumedBasic>> getAssumedBasics() async {
    await _database.ensureSeeded();
    return _database.withDatabase((db) async {
        final rows = await db.rawQuery('''
      SELECT
        ingredients.id AS ingredient_id,
        ingredients.name,
        ingredients.category,
        ingredients.image_asset,
        ingredients.translations_json,
        assumed_basics.enabled
      FROM assumed_basics
      JOIN ingredients ON ingredients.id = assumed_basics.ingredient_id
      WHERE assumed_basics.deleted_at IS NULL
        AND ingredients.deleted_at IS NULL
      ORDER BY ingredients.name COLLATE NOCASE
    ''');
        return rows.map((row) {
          Map<String, String> translations = const {};
          final rawJson = row['translations_json'] as String?;
          if (rawJson != null && rawJson.trim().isNotEmpty) {
            try {
              final decoded = jsonDecode(rawJson);
              if (decoded is Map) {
                translations = decoded.map(
                  (k, v) => MapEntry(k.toString(), v?.toString() ?? ''),
                );
              }
            } catch (_) {}
          }
          return AssumedBasic(
            ingredientId: row['ingredient_id']! as String,
            name: row['name']! as String,
            category: (row['category'] as String?) ?? 'otros',
            imageAsset: row['image_asset'] as String?,
            translations: translations,
            enabled: (row['enabled']! as int) == 1,
          );
        }).toList();
      });
  }

  @override
  Future<void> setAssumedBasic(String ingredientId, bool enabled) =>
      _database.withDatabase((db) async {
        await db.update(
          'assumed_basics',
          {
            'enabled': enabled ? 1 : 0,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          },
          where: 'ingredient_id = ? AND deleted_at IS NULL',
          whereArgs: [ingredientId],
        );
      });
}
