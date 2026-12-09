import 'dart:io';

import 'package:alacena/data/database/app_database.dart';
import 'package:alacena/data/repositories/local_repositories.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/validation/input_validation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    sqfliteFfiInit();
  });

  Future<Database> createDatabase() => databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: AppDatabase.schemaVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) => AppDatabase.createSchema(db),
    ),
  );

  test(
    'seeds stable dishes, aliases, and configurable assumed basics',
    () async {
      final db = await createDatabase();
      addTearDown(db.close);
      final repository = LocalDishRepository(AppDatabase(testDatabase: db));

      final dishes = await repository.getAll();
      final aliases = await repository.getAliases();
      final basics = await repository.getAssumedBasics();
      final json = await rootBundle.loadString('assets/data/dishes.json');

      expect(dishes.length, greaterThanOrEqualTo(40));
      expect(json, contains('10000000-0000-4000-8000-000000000040'));
      expect(aliases['calabaza'], 'Auyama');
      expect(aliases['ají gustoso'], 'Ají Cubanela');
      expect(
        basics.where((basic) => basic.enabled).map((basic) => basic.name),
        containsAll(['Sal', 'Aceite', 'Ajo']),
      );
      expect(dishes.first.steps, isNotEmpty);
    },
  );

  test('current schema creates sync-ready tables and audit columns', () async {
    final db = await createDatabase();
    addTearDown(db.close);

    expect(await db.getVersion(), AppDatabase.schemaVersion);
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
    );
    final names = tables.map((row) => row['name'] as String).toSet();
    expect(
      names,
      containsAll({
        'ingredients',
        'ingredient_aliases',
        'pantry_items',
        'shopping_items',
        'dishes',
        'dish_ingredients',
        'assumed_basics',
        'notification_events',
        'purchase_history',
      }),
    );

    for (final table in names) {
      final columns = await db.rawQuery('PRAGMA table_info("$table")');
      final columnNames = columns.map((row) => row['name'] as String).toSet();
      expect(
        columnNames,
        containsAll({'id', 'created_at', 'updated_at', 'deleted_at'}),
      );
    }
    final ingredientColumns = (await db.rawQuery(
      'PRAGMA table_info("ingredients")',
    )).map((row) => row['name'] as String);
    final dishColumns = (await db.rawQuery(
      'PRAGMA table_info("dishes")',
    )).map((row) => row['name'] as String);
    final recipeIngredientColumns = (await db.rawQuery(
      'PRAGMA table_info("dish_ingredients")',
    )).map((row) => row['name'] as String);
    expect(
      ingredientColumns,
      containsAll({'source', 'default_unit', 'translations_json'}),
    );
    expect(
      dishColumns,
      containsAll({
        'source',
        'image_asset',
        'photo_path',
        'meal_types',
        'servings',
        'prep_minutes',
        'cook_minutes',
        'difficulty',
        'note',
        'is_favorite',
      }),
    );
    expect(
      recipeIngredientColumns,
      containsAll({
        'base_amount',
        'base_unit',
        'at_taste',
        'note',
        'display_name',
      }),
    );
  });

  test(
    'upgrading a version 1 database preserves data and adds event history',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'alacena-db-migration-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final path = '${directory.path}\\alacena.db';
      final versionOne = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await AppDatabase.createSchema(db);
            await db.execute('DROP TABLE notification_events');
            await db.execute('DROP TRIGGER pantry_items_validate_insert');
            await db.execute('DROP TRIGGER pantry_items_validate_update');
            await db.execute('DROP TRIGGER shopping_items_validate_insert');
            await db.execute('DROP TRIGGER shopping_items_validate_update');
          },
        ),
      );
      await versionOne.insert('pantry_items', {
        'id': 'preserved-item',
        'name': 'auyama',
        'category': 'víveres',
        'created_at': '2026-03-19T00:00:00.000Z',
        'updated_at': '2026-03-19T00:00:00.000Z',
      });
      await versionOne.close();

      final database = AppDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePathOverride: path,
      );
      addTearDown(database.close);
      final upgraded = await database.database;
      final pantry = await upgraded.query(
        'pantry_items',
        where: 'id = ?',
        whereArgs: ['preserved-item'],
      );
      final events = await upgraded.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
        ['notification_events'],
      );

      expect(await upgraded.getVersion(), AppDatabase.schemaVersion);
      expect(pantry.single['name'], 'auyama');
      expect(events, hasLength(1));
    },
  );

  test(
    'upgrading a real version 3 schema adds notes and purchase history',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'alacena-db-v3-migration-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final path = '${directory.path}\\alacena.db';
      final versionThree = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 3,
          onCreate: (db, version) async {
            await db.execute('''
              CREATE TABLE pantry_items (
                id TEXT PRIMARY KEY, name TEXT NOT NULL, category TEXT NOT NULL,
                quantity REAL, unit TEXT, location TEXT, expires_at TEXT,
                photo_path TEXT, is_assumed INTEGER NOT NULL DEFAULT 0,
                created_at TEXT NOT NULL, updated_at TEXT NOT NULL, deleted_at TEXT
              )
            ''');
            await db.execute('''
              CREATE TABLE shopping_items (
                id TEXT PRIMARY KEY, name TEXT NOT NULL, quantity REAL, unit TEXT,
                photo_path TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL,
                deleted_at TEXT
              )
            ''');
          },
        ),
      );
      await versionThree.insert('pantry_items', {
        'id': 'pantry-v3',
        'name': 'auyama',
        'category': 'víveres',
        'quantity': 2,
        'unit': 'unidad',
        'created_at': '2026-03-19T00:00:00.000Z',
        'updated_at': '2026-03-19T00:00:00.000Z',
      });
      await versionThree.insert('shopping_items', {
        'id': 'shopping-v3',
        'name': 'arroz',
        'quantity': 1,
        'unit': 'kg',
        'created_at': '2026-03-19T00:00:00.000Z',
        'updated_at': '2026-03-19T00:00:00.000Z',
      });
      await versionThree.close();

      final database = AppDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePathOverride: path,
      );
      addTearDown(database.close);
      final upgraded = await database.database;
      final pantry = await upgraded.query('pantry_items');
      final shopping = await upgraded.query('shopping_items');

      expect(await upgraded.getVersion(), AppDatabase.schemaVersion);
      expect(pantry.single['name'], 'auyama');
      expect(pantry.single['note'], isNull);
      expect(shopping.single['name'], 'arroz');
      expect(shopping.single['note'], isNull);
      expect(
        await upgraded.rawQuery(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name = 'purchase_history'",
        ),
        hasLength(1),
      );
    },
  );

  test(
    'upgrading a version 5 database preserves existing recipe data',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'alacena-db-v5-migration-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final path = '${directory.path}\\alacena.db';
      final versionFive = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 5,
          onCreate: (db, version) async {
            await db.execute('''
            CREATE TABLE ingredients (
              id TEXT PRIMARY KEY, name TEXT NOT NULL UNIQUE,
              category TEXT NOT NULL, created_at TEXT NOT NULL,
              updated_at TEXT NOT NULL, deleted_at TEXT
            )
          ''');
            await db.execute('''
            CREATE TABLE dishes (
              id TEXT PRIMARY KEY, name TEXT NOT NULL, meal TEXT NOT NULL,
              description TEXT NOT NULL DEFAULT '', image TEXT,
              steps_json TEXT NOT NULL DEFAULT '[]',
              translations_json TEXT NOT NULL DEFAULT '{}',
              created_at TEXT NOT NULL, updated_at TEXT NOT NULL,
              deleted_at TEXT
            )
          ''');
            await db.execute('''
            CREATE TABLE dish_ingredients (
              id TEXT PRIMARY KEY, dish_id TEXT NOT NULL,
              ingredient_id TEXT NOT NULL, amount REAL, unit TEXT,
              optional INTEGER NOT NULL DEFAULT 0, position INTEGER NOT NULL,
              created_at TEXT NOT NULL, updated_at TEXT NOT NULL,
              deleted_at TEXT
            )
          ''');
            await db.insert('ingredients', {
              'id': 'legacy-ingredient',
              'name': 'auyama',
              'category': 'víveres',
              'created_at': '2026-03-19T00:00:00.000Z',
              'updated_at': '2026-03-19T00:00:00.000Z',
            });
            await db.insert('dishes', {
              'id': 'legacy-dish',
              'name': 'Sancocho',
              'meal': 'almuerzo',
              'description': 'Receta existente',
              'steps_json': '["Cocinar"]',
              'translations_json': '{}',
              'created_at': '2026-03-19T00:00:00.000Z',
              'updated_at': '2026-03-19T00:00:00.000Z',
            });
            await db.insert('dish_ingredients', {
              'id': 'legacy-link',
              'dish_id': 'legacy-dish',
              'ingredient_id': 'legacy-ingredient',
              'amount': 1,
              'unit': 'unidad',
              'optional': 0,
              'position': 0,
              'created_at': '2026-03-19T00:00:00.000Z',
              'updated_at': '2026-03-19T00:00:00.000Z',
            });
          },
        ),
      );
      await versionFive.close();
      final database = AppDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePathOverride: path,
      );
      addTearDown(database.close);

      final upgraded = await database.database;
      final dish = (await upgraded.query('dishes')).single;
      final ingredient = (await upgraded.query('ingredients')).single;
      final relation = (await upgraded.query('dish_ingredients')).single;

      expect(await upgraded.getVersion(), AppDatabase.schemaVersion);
      expect(dish['name'], 'Sancocho');
      expect(dish['source'], 'seed');
      expect(dish['image_asset'], isNull);
      expect(ingredient['name'], 'auyama');
      expect(ingredient['source'], 'seed');
      expect(ingredient['default_unit'], 'unidad');
      expect(relation['ingredient_id'], 'legacy-ingredient');
      expect(relation['at_taste'], 0);
    },
  );

  test(
    'reopens an externally closed connection without losing records',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'alacena-db-reopen-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final database = AppDatabase(
        databaseFactoryOverride: databaseFactoryFfi,
        databasePathOverride: '${directory.path}\\alacena.db',
      );
      addTearDown(database.close);
      final db = await database.database;
      await db.insert('pantry_items', {
        'id': 'reopen-item',
        'name': 'auyama',
        'category': 'víveres',
        'quantity': 1,
        'unit': 'unidad',
        'created_at': '2026-03-19T00:00:00.000Z',
        'updated_at': '2026-03-19T00:00:00.000Z',
      });

      await database.close();
      final items = await LocalPantryRepository(database).getAll();

      expect(items.map((item) => item.name), ['auyama']);
      expect((await database.database).isOpen, isTrue);
    },
  );

  test(
    'marking a shopping item bought moves it to pantry atomically',
    () async {
      final db = await createDatabase();
      addTearDown(db.close);
      final database = AppDatabase(testDatabase: db);
      final shopping = LocalShoppingRepository(database);
      final pantry = LocalPantryRepository(database);
      await shopping.add(
        const ShoppingItem(
          id: 'item-to-buy',
          name: 'yuca',
          quantity: 2,
          unit: 'uds',
          note: '  comprar para el sancocho  ',
        ),
      );

      await shopping.markBought('item-to-buy');

      expect(await shopping.getAll(), isEmpty);
      final pantryItems = await pantry.getAll();
      expect(pantryItems, hasLength(1));
      expect(pantryItems.single.name, 'yuca');
      expect(pantryItems.single.quantity, 2);
      expect(pantryItems.single.unit, 'unidad');
      expect(pantryItems.single.note, 'comprar para el sancocho');
      final removed = await db.query(
        'shopping_items',
        where: 'id = ?',
        whereArgs: ['item-to-buy'],
      );
      expect(removed.single['deleted_at'], isNotNull);
    },
  );

  test(
    're-seeding never overwrites user recipes or catalog ingredients',
    () async {
      final db = await createDatabase();
      addTearDown(db.close);
      final database = AppDatabase(testDatabase: db);
      final repository = LocalDishRepository(database);
      final seed = (await repository.getAll()).first;
      await db.update(
        'dishes',
        {
          'source': 'user',
          'name': 'Copia propia protegida',
          'description': 'No modificar',
          'steps_json': '["Paso de copia"]',
        },
        where: 'id = ?',
        whereArgs: [seed.id],
      );
      await repository.createUserIngredient(
        name: 'Mi ingrediente',
        category: 'otros',
        defaultUnit: 'kg',
      );
      await db.insert('dishes', {
        'id': 'user-dish-stable',
        'name': 'Mi receta',
        'meal': 'cena',
        'meal_types': '["cena"]',
        'source': 'user',
        'description': 'Texto del usuario',
        'steps_json': '["Paso propio"]',
        'translations_json': '{}',
        'created_at': '2026-03-19T00:00:00.000Z',
        'updated_at': '2026-03-19T00:00:00.000Z',
      });
      final ingredientBefore = (await db.query(
        'ingredients',
        where: 'name = ?',
        whereArgs: ['Mi ingrediente'],
      )).single;

      await database.seedIfNeeded();

      final dishAfter = (await db.query(
        'dishes',
        where: 'id = ?',
        whereArgs: ['user-dish-stable'],
      )).single;
      final ingredientAfter = (await db.query(
        'ingredients',
        where: 'id = ?',
        whereArgs: [ingredientBefore['id']],
      )).single;
      final protectedSeedIdAfter = (await db.query(
        'dishes',
        where: 'id = ?',
        whereArgs: [seed.id],
      )).single;
      expect(dishAfter['name'], 'Mi receta');
      expect(dishAfter['description'], 'Texto del usuario');
      expect(dishAfter['steps_json'], '["Paso propio"]');
      expect(dishAfter['source'], 'user');
      expect(ingredientAfter['name'], 'Mi ingrediente');
      expect(ingredientAfter['category'], 'otros');
      expect(ingredientAfter['source'], 'user');
      expect(ingredientAfter['default_unit'], 'kg');
      expect(protectedSeedIdAfter['source'], 'user');
      expect(protectedSeedIdAfter['name'], 'Copia propia protegida');
      expect(protectedSeedIdAfter['description'], 'No modificar');
      expect(protectedSeedIdAfter['steps_json'], '["Paso de copia"]');
    },
  );

  test(
    'recipe repository saves literal user content and protects seeds',
    () async {
      final db = await createDatabase();
      addTearDown(db.close);
      final repository = LocalDishRepository(AppDatabase(testDatabase: db));
      final seeds = await repository.getAll();
      final catalog = await repository.getIngredientCatalog();
      final rice = catalog.firstWhere(
        (ingredient) => ingredient.name == 'Arroz',
      );
      final userIngredient = await repository.createUserIngredient(
        name: 'Yautía amarilla',
        category: 'víveres',
        defaultUnit: 'kg',
        aliases: ['malanga amarilla'],
      );
      expect(userIngredient.isUserIngredient, isTrue);
      expect(userIngredient.displayName('ja'), 'Yautía amarilla');
      expect(
        (await repository.findIngredientMatches(
          'rice',
        )).map((item) => item.name),
        contains('Arroz'),
      );
      expect(
        (await repository.findSimilarIngredients(
          'auyma',
        )).map((item) => item.name),
        contains('Auyama'),
      );
      expect(
        (await repository.findIngredientMatches(
          'auyáma',
        )).map((item) => item.name),
        contains('Auyama'),
      );
      expect(
        (await repository.findIngredientMatches(
          'malanga amarilla',
        )).map((item) => item.id),
        contains(userIngredient.id),
      );

      final recipe = Dish(
        id: 'user-recipe-1',
        source: 'user',
        name: 'Mi arroz especial',
        meal: 'cena',
        mealTypes: const ['cena', 'almuerzo'],
        description: 'Texto literal',
        servings: 4,
        prepMinutes: 10,
        cookMinutes: 25,
        difficulty: 'media',
        note: 'Consejo propio',
        ingredients: [
          DishIngredient(
            ingredientId: rice.id,
            name: 'rice',
            amount: 0.5,
            unit: 'kg',
            baseAmount: 500,
            baseUnit: 'g',
          ),
          DishIngredient(
            ingredientId: userIngredient.id,
            name: 'Yautía amarilla',
            atTaste: true,
            optional: true,
          ),
        ],
        steps: const ['Cocinar a fuego lento.'],
      );
      await repository.saveUserRecipe(recipe);

      final saved = (await repository.getAll()).singleWhere(
        (dish) => dish.id == recipe.id,
      );
      expect(saved.isUserRecipe, isTrue);
      expect(saved.name, 'Mi arroz especial');
      expect(saved.description, 'Texto literal');
      expect(saved.localizedSteps('ja'), ['Cocinar a fuego lento.']);
      expect(saved.ingredients.first.name, 'rice');
      expect(saved.ingredients.first.baseAmount, 500);
      expect(saved.ingredients.first.baseUnit, 'g');
      expect(saved.ingredients.last.atTaste, isTrue);
      expect(saved.ingredients.last.optional, isTrue);
      expect(saved.note, 'Consejo propio');

      final seed = seeds.first;
      await expectLater(repository.deleteUserRecipe(seed.id), throwsStateError);
      await expectLater(
        repository.saveUserRecipe(
          Dish(
            id: seed.id,
            source: 'user',
            name: 'Intento de edición',
            meal: seed.meal,
            ingredients: recipe.ingredients,
            steps: const ['No debe sobrescribir'],
          ),
        ),
        throwsStateError,
      );

      await repository.deleteUserRecipe(recipe.id);
      expect(
        (await repository.getAll()).any((dish) => dish.id == recipe.id),
        isFalse,
      );
      await repository.restoreUserRecipe(recipe.id);
      expect(
        (await repository.getAll()).any((dish) => dish.id == recipe.id),
        isTrue,
      );
    },
  );

  test(
    'repositories save optional notes, sanitize them, and allow clearing',
    () async {
      final db = await createDatabase();
      addTearDown(db.close);
      final pantry = LocalPantryRepository(AppDatabase(testDatabase: db));
      final shopping = LocalShoppingRepository(AppDatabase(testDatabase: db));

      await pantry.save(
        const PantryItem(
          id: 'pantry-note',
          name: 'yuca',
          quantity: 1,
          unit: 'unidad',
          note: '  para el almuerzo\u200B  ',
        ),
      );
      await shopping.add(
        const ShoppingItem(
          id: 'shopping-note',
          name: 'arroz',
          quantity: 1,
          unit: 'kg',
        ),
      );
      expect((await pantry.getAll()).single.note, 'para el almuerzo');
      expect((await shopping.getAll()).single.note, isNull);

      await shopping.update(
        const ShoppingItem(
          id: 'shopping-note',
          name: 'arroz',
          quantity: 1,
          unit: 'kg',
          note: 'para moro',
        ),
      );
      expect((await shopping.getAll()).single.note, 'para moro');
      await shopping.update(
        const ShoppingItem(
          id: 'shopping-note',
          name: 'arroz',
          quantity: 1,
          unit: 'kg',
          note: '   ',
        ),
      );
      expect((await shopping.getAll()).single.note, isNull);
    },
  );

  test(
    'repositories enforce required quantities and normalize unit aliases',
    () async {
      final db = await createDatabase();
      addTearDown(db.close);
      final database = AppDatabase(testDatabase: db);
      final pantry = LocalPantryRepository(database);
      final shopping = LocalShoppingRepository(database);

      expect(
        () => pantry.save(
          const PantryItem(
            id: 'invalid-pantry',
            name: 'yuca',
            quantity: null,
            unit: 'unidad',
          ),
        ),
        throwsA(isA<InputValidationException>()),
      );
      expect(
        () => pantry.save(
          const PantryItem(
            id: 'incompatible-unit',
            name: 'pollo',
            category: 'carnes',
            quantity: 1,
            unit: 'cda',
          ),
        ),
        throwsA(isA<InputValidationException>()),
      );

      await shopping.add(
        const ShoppingItem(
          id: 'unit-alias',
          name: 'yuca',
          quantity: 2,
          unit: 'uds',
        ),
      );
      final stored = await shopping.getAll();
      expect(stored.single.unit, 'unidad');

      await shopping.update(
        const ShoppingItem(
          id: 'unit-alias',
          name: 'yuca',
          quantity: 3,
          unit: 'unidad',
        ),
      );
      expect((await shopping.getAll()).single.quantity, 3);
    },
  );

  test('undo restores soft-deleted pantry and shopping items', () async {
    final db = await createDatabase();
    addTearDown(db.close);
    final database = AppDatabase(testDatabase: db);
    final pantry = LocalPantryRepository(database);
    final shopping = LocalShoppingRepository(database);
    await pantry.save(
      const PantryItem(
        id: 'undo-pantry',
        name: 'yuca',
        quantity: 1,
        unit: 'unidad',
      ),
    );
    await shopping.add(
      const ShoppingItem(
        id: 'undo-shopping',
        name: 'arroz',
        quantity: 1,
        unit: 'unidad',
      ),
    );

    await pantry.delete('undo-pantry');
    await shopping.delete('undo-shopping');
    expect(await pantry.getAll(), isEmpty);
    expect(await shopping.getAll(), isEmpty);

    await pantry.restoreDeleted('undo-pantry');
    await shopping.restoreDeleted('undo-shopping');
    expect((await pantry.getAll()).single.name, 'yuca');
    expect((await shopping.getAll()).single.name, 'arroz');
  });
}
