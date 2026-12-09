import '../models.dart';

abstract interface class PantryRepository {
  Future<List<PantryItem>> getAll();
  Future<void> save(PantryItem item);
  Future<void> delete(String id);
  Future<void> restoreDeleted(String id);
}

abstract interface class ShoppingRepository {
  Future<List<ShoppingItem>> getAll();
  Future<void> add(ShoppingItem item);
  Future<void> update(ShoppingItem item);
  Future<String?> markBought(String id);
  Future<void> delete(String id);
  Future<void> restoreDeleted(String id);
}

abstract interface class PurchaseHistoryRepository {
  Future<List<PurchaseHistoryEntry>> getAll();
  Future<void> reversePurchase(String id);
  Future<void> delete(String id);
  Future<void> clearAll();
}

class PurchaseReversalConflict implements Exception {
  const PurchaseReversalConflict();
}

abstract interface class DishRepository {
  Future<List<Dish>> getAll();
  Future<Map<String, String>> getAliases();
  Future<List<AssumedBasic>> getAssumedBasics();
  Future<void> setAssumedBasic(String ingredientId, bool enabled);
  Future<List<CatalogIngredient>> getIngredientCatalog();
  Future<List<CatalogIngredient>> findIngredientMatches(String query);
  Future<List<CatalogIngredient>> findSimilarIngredients(String query);
  Future<CatalogIngredient> createUserIngredient({
    required String name,
    required String category,
    required String defaultUnit,
    List<String> aliases,
  });
  Future<void> saveUserRecipe(Dish recipe);
  Future<void> deleteUserRecipe(String id);
  Future<void> restoreUserRecipe(String id);
  Future<void> setDishFavorite(String id, bool isFavorite);
}
