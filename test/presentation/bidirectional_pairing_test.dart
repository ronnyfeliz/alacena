import 'package:alacena/app.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/repositories/repositories.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'opening a drink shows recommended dishes and navigates bidirectionally to food and back to drink',
    (tester) async {
      const drink = Dish(
        id: 'drink-1',
        name: 'Limonada Fresca',
        meal: 'bebida',
        mealTypes: ['bebida'],
        category: 'Bebidas',
        description: 'Bebida fría de limón natural.',
        ingredients: [DishIngredient(name: 'limón')],
        steps: ['Exprimir y servir frío.'],
      );
      const food = Dish(
        id: 'food-1',
        name: 'Pescado al Coco',
        meal: 'almuerzo',
        mealTypes: ['almuerzo'],
        category: 'Almuerzos',
        description: 'Filete de pescado en salsa cremosa de coco.',
        prepMinutes: 15,
        cookMinutes: 20,
        ingredients: [
          DishIngredient(name: 'pescado'),
          DishIngredient(name: 'coco'),
        ],
        steps: ['Cocinar el pescado en leche de coco.'],
      );

      final dishRepo = _PairingDishRepo([drink, food]);
      final pantryRepo = _EmptyPantryRepo();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            dishRepositoryProvider.overrideWithValue(dishRepo),
            pantryRepositoryProvider.overrideWithValue(pantryRepo),
          ],
          child: const MaterialApp(
            locale: Locale('es'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: DishesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open the drink from the Drinks filter chip.
      final drinksChip = find.widgetWithText(ChoiceChip, 'Bebidas');
      await tester.ensureVisible(drinksChip);
      await tester.tap(drinksChip);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Limonada Fresca'));
      await tester.pumpAndSettle();

      // Scroll the detail sheet so the recommendation card is above the bottom CTA.
      await tester.drag(find.byType(ListView).last, const Offset(0, -250));
      await tester.pumpAndSettle();

      // Verify "Platillo recomendado" section, metadata, and gastronomic reason.
      expect(find.text('Platillo recomendado'), findsOneWidget);
      expect(find.text('Pescado al Coco'), findsOneWidget);
      expect(find.text('Almuerzos · 35 min'), findsOneWidget);
      expect(
        find.text(
          'Las notas cítricas realzan la frescura de pescados y mariscos.',
        ),
        findsOneWidget,
      );

      // Tap recommended dish -> opens its detail sheet with "Bebida recomendada".
      await tester.tap(find.text('Pescado al Coco'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).last, const Offset(0, -250));
      await tester.pumpAndSettle();

      expect(find.text('Bebida recomendada'), findsOneWidget);
      expect(find.text('Limonada Fresca'), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

class _EmptyPantryRepo implements PantryRepository {
  @override
  Future<List<PantryItem>> getAll() async => const [];
  @override
  Future<void> save(PantryItem item) async {}
  @override
  Future<void> delete(String id) async {}
  @override
  Future<void> restoreDeleted(String id) async {}
}

class _PairingDishRepo implements DishRepository {
  _PairingDishRepo(this.dishes);
  final List<Dish> dishes;

  @override
  Future<List<Dish>> getAll() async => dishes;
  @override
  Future<Map<String, String>> getAliases() async => const {};
  @override
  Future<List<AssumedBasic>> getAssumedBasics() async => const [];
  @override
  Future<void> setAssumedBasic(String ingredientId, bool enabled) async {}
  @override
  Future<List<CatalogIngredient>> getIngredientCatalog() async => const [];
  @override
  Future<List<CatalogIngredient>> findIngredientMatches(String query) async =>
      const [];
  @override
  Future<List<CatalogIngredient>> findSimilarIngredients(String query) async =>
      const [];
  @override
  Future<CatalogIngredient> createUserIngredient({
    required String name,
    required String category,
    required String defaultUnit,
    List<String> aliases = const [],
  }) => throw UnimplementedError();
  @override
  Future<void> saveUserRecipe(Dish recipe) async {}
  @override
  Future<void> deleteUserRecipe(String id) async {}
  @override
  Future<void> restoreUserRecipe(String id) async {}
  @override
  Future<void> setDishFavorite(String id, bool isFavorite) async {}
}
