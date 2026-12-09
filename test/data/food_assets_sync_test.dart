import 'dart:convert';

import 'package:alacena/data/database/app_database.dart';
import 'package:alacena/data/repositories/local_repositories.dart';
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

  test('food asset sync repairs legacy rows and inserts aliases', () async {
    final db = await createDatabase();
    addTearDown(db.close);
    final now = DateTime.now().toUtc().toIso8601String();

    Future<void> insertIngredient(
      String id,
      String name,
      String category,
      String? image,
    ) async {
      await db.insert('ingredients', {
        'id': id,
        'name': name,
        'category': category,
        'source': 'seed',
        'default_unit': 'unidad',
        'translations_json': jsonEncode({'es': name}),
        'image_asset': image,
        'created_at': now,
        'updated_at': now,
      });
    }

    await insertIngredient(
      'fresa-id',
      'Fresa',
      'viveres',
      'assets/food/fruits/berries/fruit-strawberry.webp',
    );
    await insertIngredient(
      'melon-id',
      'Melón',
      'víveres',
      'assets/food/fruits/melons/fruit-melon.webp',
    );
    await insertIngredient(
      'guandules-verdes-id',
      'Guandules Verdes',
      'granos',
      'assets/food/legumes/beans/legume-pigeon-peas.jpeg',
    );
    await insertIngredient('ajo-id', 'ajo', 'v?veres', null);
    await insertIngredient(
      'azucar-legacy-id',
      'Az?car',
      'condimentos',
      'assets/food/condiments/sweeteners/condiment-sugar.webp',
    );
    await insertIngredient(
      'placeholder-id',
      'Ingredientes según receta original',
      'otros',
      null,
    );
    await insertIngredient(
      'atun-legacy-id',
      'Atún',
      'carnes',
      'assets/food/canned/fish/canned-tuna.webp',
    );
    await insertIngredient(
      'sardinas-legacy-id',
      'Sardinas (Sardines)',
      'carnes',
      'assets/food/canned/fish/canned-sardines.webp',
    );
    await insertIngredient(
      'avena-legacy-id',
      'Avena (Oatmeal)',
      'granos',
      'assets/food/grains/cereals/grain-oats.jpg',
    );
    await insertIngredient(
      'platano-legacy-id',
      'Plátanos Verdes',
      'viveres',
      'assets/food/fruits/tropical/fruit-green-plantain.webp',
    );
    await insertIngredient(
      'queso-legacy-id',
      'Queso Para Freír',
      'lacteos',
      'assets/food/dairy/cheese/dairy-frying-cheese.webp',
    );

    await AppDatabase.syncFoodAssets(db);

    final fresa = (await db.query(
      'ingredients',
      where: 'name = ?',
      whereArgs: ['Fresa'],
    )).single;
    final melon = (await db.query(
      'ingredients',
      where: 'name = ?',
      whereArgs: ['Melón'],
    )).single;
    final guandulesNegros = (await db.query(
      'ingredients',
      where: 'name = ?',
      whereArgs: ['Guandules Negros'],
    )).single;
    final guandulesVerdes = (await db.query(
      'ingredients',
      where: 'name = ?',
      whereArgs: ['Guandules Verdes'],
    )).single;
    final aliases = await db.query('ingredient_aliases');
    final placeholders = await db.query(
      'ingredients',
      where: 'deleted_at IS NULL AND name LIKE ?',
      whereArgs: ['Ingredientes seg%'],
    );
    final active = await db.query(
      'ingredients',
      columns: ['name', 'category'],
      where: 'deleted_at IS NULL',
    );

    expect(fresa['image_asset'], endsWith('fruit-strawberry-desktop.webp'));
    expect(melon['image_asset'], endsWith('fruit-melon-desktop.webp'));
    expect(
      guandulesNegros['image_asset'],
      endsWith('legume-black-pigeon-peas.webp'),
    );
    expect(guandulesVerdes['image_asset'], endsWith('legume-pigeon-peas.jpeg'));
    expect(aliases.length, greaterThan(20));
    expect(placeholders, isEmpty);
    expect(
      await db.query(
        'ingredients',
        where: "deleted_at IS NULL AND name LIKE '%?%'",
      ),
      isEmpty,
    );
    final azucarRows = await db.query(
      'ingredients',
      where: "deleted_at IS NULL AND name LIKE 'Az%car'",
    );
    expect(azucarRows.length, 1);
    expect(azucarRows.single['name'], 'Azúcar');
    final bilingual = await db.query(
      'ingredients',
      where:
          "deleted_at IS NULL AND name IN ('Atún', 'Sardinas (Sardines)', "
          "'Avena (Oatmeal)', 'Plátanos Verdes', 'Queso Para Freír')",
    );
    expect(bilingual, isEmpty);
    expect(
      await db.query(
        'ingredients',
        where:
            "deleted_at IS NULL AND name LIKE '%(%' AND name <> 'Tuna (Atún)'",
      ),
      isEmpty,
    );
    for (final expected in [
      'Tuna (Atún)',
      'Sardinas',
      'Avena',
      'Plátano Verde',
      'Queso de Freír',
      'Guineo',
    ]) {
      expect(
        await db.query(
          'ingredients',
          where: 'deleted_at IS NULL AND name = ?',
          whereArgs: [expected],
        ),
        hasLength(1),
        reason: 'expected one active "$expected" row',
      );
    }
    for (final row in active) {
      final name = row['name']! as String;
      expect(
        name[0],
        name[0].toUpperCase(),
        reason: 'ingredient "$name" must start with an uppercase letter',
      );
      expect(
        name,
        isNot(name.toLowerCase()),
        reason: 'ingredient "$name" must not be all lowercase',
      );
      expect(row['category'], isNot('v?veres'));
    }
  });

  test('seeding skips placeholder ingredients and title-cases foods', () async {
    final db = await createDatabase();
    addTearDown(db.close);
    final repository = LocalDishRepository(AppDatabase(testDatabase: db));

    final dishes = await repository.getAll();
    final catalog = await repository.getIngredientCatalog();

    final placeholderLike = catalog.where(
      (ingredient) =>
          ingredient.name.toLowerCase().startsWith('ingredientes seg'),
    );
    expect(placeholderLike, isEmpty);
    expect(
      catalog.where(
        (ingredient) =>
            ingredient.name == ingredient.name.toLowerCase() &&
            ingredient.name.toUpperCase() != ingredient.name,
      ),
      isEmpty,
    );
    expect(dishes, isNotEmpty);
    final aliasesByIngredient = await db.query('ingredient_aliases');
    expect(aliasesByIngredient.length, greaterThan(5));
  });

  test('ingredients added for locrios and sweets get their catalog photos',
      () async {
    final db = await createDatabase();
    addTearDown(db.close);
    final repository = LocalDishRepository(AppDatabase(testDatabase: db));
    await repository.getAll();

    const expected = {
      'Habas': 'assets/food/legumes/beans/legume-fava-beans.webp',
      'Nuez Moscada': 'assets/food/spices/ground-spices/spice-nutmeg.webp',
      'Trigo': 'assets/food/grains/cereals/grain-wheat.webp',
      'Molleja de Pollo':
          'assets/food/meats/poultry/meat-chicken-gizzards.webp',
    };
    for (final entry in expected.entries) {
      final rows = await db.query(
        'ingredients',
        where: 'deleted_at IS NULL AND name = ?',
        whereArgs: [entry.key],
      );
      expect(rows, hasLength(1), reason: entry.key);
      expect(rows.single['image_asset'], entry.value, reason: entry.key);
    }
  });
}
