import 'package:alacena/data/database/app_database.dart';
import 'package:alacena/data/repositories/local_repositories.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/repositories/repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  Future<Database> createDatabase() => databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: AppDatabase.schemaVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) => AppDatabase.createSchema(db),
    ),
  );

  test(
    'buying and undoing a new pantry item restores the shopping item',
    () async {
      final db = await createDatabase();
      addTearDown(db.close);
      final database = AppDatabase(testDatabase: db);
      final shopping = LocalShoppingRepository(database);
      final pantry = LocalPantryRepository(database);
      final history = LocalPurchaseHistoryRepository(database);
      await shopping.add(
        const ShoppingItem(
          id: 'shopping-new',
          name: 'yuca',
          quantity: 2,
          unit: 'kg',
          note: 'Para el sancocho',
        ),
      );

      final historyId = await shopping.markBought('shopping-new');

      expect(historyId, isNotNull);
      expect(await shopping.getAll(), isEmpty);
      expect((await pantry.getAll()).single.note, 'Para el sancocho');
      final entry = (await history.getAll()).single;
      expect(entry.quantity, 2);
      expect(entry.unit, 'kg');
      expect(entry.note, 'Para el sancocho');
      expect(entry.pantryCreated, isTrue);
      expect(entry.quantityAdded, 2);

      await history.reversePurchase(historyId!);

      expect(await pantry.getAll(), isEmpty);
      expect((await shopping.getAll()).single.id, 'shopping-new');
      expect(await history.getAll(), isEmpty);
    },
  );

  test(
    'buying compatible stock preserves its note and reversal subtracts exactly',
    () async {
      final db = await createDatabase();
      addTearDown(db.close);
      final database = AppDatabase(testDatabase: db);
      final shopping = LocalShoppingRepository(database);
      final pantry = LocalPantryRepository(database);
      final history = LocalPurchaseHistoryRepository(database);
      await pantry.save(
        const PantryItem(
          id: 'pantry-existing',
          name: 'arroz',
          quantity: 3,
          unit: 'kg',
          note: 'Integral',
        ),
      );
      await shopping.add(
        const ShoppingItem(
          id: 'shopping-existing',
          name: 'arroz',
          quantity: 2,
          unit: 'kg',
          note: 'Marca preferida',
        ),
      );

      final historyId = await shopping.markBought('shopping-existing');

      final stocked = (await pantry.getAll()).single;
      expect(stocked.quantity, 5);
      expect(stocked.note, 'Integral');
      expect((await history.getAll()).single.pantryCreated, isFalse);
      await history.reversePurchase(historyId!);

      final restored = (await pantry.getAll()).single;
      expect(restored.quantity, 3);
      expect(restored.note, 'Integral');
      expect((await shopping.getAll()).single.id, 'shopping-existing');
    },
  );

  test(
    'reversal refuses to overwrite inventory changed after purchase',
    () async {
      final db = await createDatabase();
      addTearDown(db.close);
      final database = AppDatabase(testDatabase: db);
      final shopping = LocalShoppingRepository(database);
      final pantry = LocalPantryRepository(database);
      final history = LocalPurchaseHistoryRepository(database);
      await shopping.add(
        const ShoppingItem(
          id: 'shopping-conflict',
          name: 'habichuelas',
          quantity: 1,
          unit: 'kg',
        ),
      );
      final historyId = await shopping.markBought('shopping-conflict');
      final bought = (await pantry.getAll()).single;
      await pantry.save(
        PantryItem(
          id: bought.id,
          name: bought.name,
          category: bought.category,
          quantity: 4,
          unit: bought.unit,
          note: 'Actualizado después de comprar',
        ),
      );

      await expectLater(
        history.reversePurchase(historyId!),
        throwsA(isA<PurchaseReversalConflict>()),
      );

      expect((await pantry.getAll()).single.quantity, 4);
      expect(await shopping.getAll(), isEmpty);
      expect(await history.getAll(), hasLength(1));
    },
  );

  test('incompatible units create separate pantry stock', () async {
    final db = await createDatabase();
    addTearDown(db.close);
    final database = AppDatabase(testDatabase: db);
    final shopping = LocalShoppingRepository(database);
    final pantry = LocalPantryRepository(database);
    await pantry.save(
      const PantryItem(
        id: 'pantry-kilograms',
        name: 'azúcar',
        quantity: 1,
        unit: 'kg',
      ),
    );
    await shopping.add(
      const ShoppingItem(
        id: 'shopping-units',
        name: 'azúcar',
        quantity: 2,
        unit: 'unidad',
      ),
    );

    await shopping.markBought('shopping-units');

    final items = await pantry.getAll();
    expect(items, hasLength(2));
    expect(items.map((item) => item.quantity), containsAll([1, 2]));
  });
}
