import 'package:alacena/app.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/repositories/repositories.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:alacena/presentation/screens/recipe_editor_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _sampleFoodAsset = 'assets/food/grains/rice/grain-rice.webp';
const _sampleDishAsset = 'assets/dishes/catalog/lunch/platos/lunch-platos-moro-de-guandules.webp';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'pantry separates photo zoom viewer from read-only card tap and skips empty viewer',
    (tester) async {
      final pantryRepo = _FakePantryRepo([
        const PantryItem(
          id: 'p-img',
          name: 'Arroz Blanco',
          category: 'granos',
          quantity: 2,
          unit: 'kg',
          imageAsset: _sampleFoodAsset,
        ),
        const PantryItem(
          id: 'p-no-img',
          name: 'Sal Marina',
          category: 'especias',
          quantity: 1,
          unit: 'paquete',
        ),
      ]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [pantryRepositoryProvider.overrideWithValue(pantryRepo)],
          child: const MaterialApp(
            locale: Locale('es'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: PantryScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Only the item with an image exposes the photo viewer tap target.
      expect(find.bySemanticsLabel('Ver fotografía'), findsOneWidget);

      // Tapping the photo opens the zoomable viewer, NOT the read-only dialog.
      await tester.tap(find.bySemanticsLabel('Ver fotografía'));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);

      // Close viewer via its close button.
      await tester.tap(find.byTooltip('Cerrar'));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsNothing);

      // Tapping the card title opens the read-only details dialog (no TextField).
      await tester.tap(find.text('Arroz Blanco'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        findsNothing,
      );

      // Tapping the preview inside the read-only dialog opens the zoom viewer.
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.bySemanticsLabel('Ver fotografía'),
        ).last,
      );
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);

      await tester.tap(find.byTooltip('Cerrar'));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsNothing);
      expect(find.byType(AlertDialog), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Cerrar'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);

      // Item without image opens read-only details, never an empty viewer.
      await tester.tap(find.text('Sal Marina'));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsNothing);
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'recipes separate thumbnail/hero zoom from detail navigation and only allow editing user recipes',
    (tester) async {
      final seedDish = const Dish(
        id: 'seed-1',
        source: 'seed',
        name: 'Moro de Guandules',
        meal: 'cualquier',
        mealTypes: ['cualquier'],
        description: 'Clásico dominicano.',
        image: _sampleDishAsset,
        ingredients: [DishIngredient(name: 'arroz', ingredientId: 'rice')],
        steps: ['Cocinar el moro.'],
      );
      final userDish = const Dish(
        id: 'user-1',
        source: 'user',
        name: 'Receta Casera',
        meal: 'cualquier',
        mealTypes: ['cualquier'],
        category: 'granos',
        description: 'Hecha en casa.',
        ingredients: [DishIngredient(name: 'arroz', ingredientId: 'rice')],
        steps: ['Preparar todo.'],
      );
      final dishRepo = _FakeDishRepo([seedDish, userDish]);
      final pantryRepo = _FakePantryRepo(const []);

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

      // Tapping the recipe thumbnail opens the zoom viewer without opening details.
      expect(find.bySemanticsLabel('Ver fotografía'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Ver fotografía'));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);
      expect(find.text('Ingredientes'), findsNothing);

      // Close viewer.
      await tester.tap(find.byTooltip('Cerrar'));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsNothing);

      // Tapping the seed recipe opens details without an Edit button.
      await tester.tap(find.text('Moro de Guandules'));
      await tester.pumpAndSettle();
      expect(find.text('Ingredientes'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Editar'), findsNothing);

      // Tapping the hero image inside details opens the zoom viewer.
      await tester.tap(find.bySemanticsLabel('Ver fotografía').last);
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await tester.tap(find.byTooltip('Cerrar'));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsNothing);

      // Close seed recipe sheet.
      Navigator.of(tester.element(find.text('Ingredientes'))).pop();
      await tester.pumpAndSettle();

      // Opening the user recipe shows the explicit Edit button.
      await tester.tap(find.text('Receta Casera'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(FilledButton, 'Editar'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'recipe editor preloads and updates user recipe without duplicating and blocks seed recipes',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final seedDish = const Dish(
        id: 'seed-protected',
        source: 'seed',
        name: 'Sancocho Base',
        meal: 'almuerzo',
        mealTypes: ['almuerzo'],
        description: 'Original.',
        ingredients: [DishIngredient(name: 'arroz', ingredientId: 'rice')],
        steps: ['Hervir.'],
      );
      final userDish = const Dish(
        id: 'user-edit-1',
        source: 'user',
        name: 'Arroz Especial',
        meal: 'almuerzo',
        mealTypes: ['almuerzo'],
        category: 'granos',
        description: 'Descripción inicial',
        servings: 4,
        prepMinutes: 10,
        cookMinutes: 25,
        difficulty: 'fácil',
        note: 'Nota inicial',
        ingredients: [
          DishIngredient(
            name: 'arroz',
            ingredientId: 'rice',
            amount: 2,
            unit: 'kg',
          ),
        ],
        steps: ['Paso original.'],
      );
      final dishRepo = _FakeDishRepo([seedDish, userDish]);

      // 1. Seed recipe cannot be opened for editing.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [dishRepositoryProvider.overrideWithValue(dishRepo)],
          child: const MaterialApp(
            locale: Locale('es'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: RecipeEditorScreen(recipeId: 'seed-protected'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('No se pudo cargar la receta.'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());

      // 2. User recipe preloads all fields and updates in place without duplicating.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [dishRepositoryProvider.overrideWithValue(dishRepo)],
          child: MaterialApp(
            locale: const Locale('es'),
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            const RecipeEditorScreen(recipeId: 'user-edit-1'),
                      ),
                    ),
                    child: const Text('Editar'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();

      expect(find.text('Editar receta'), findsOneWidget);
      expect(find.text('Arroz Especial'), findsOneWidget);
      expect(find.text('Descripción inicial'), findsOneWidget);
      expect(find.text('Granos'), findsOneWidget);

      final nameField = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.labelText == 'Nombre',
      );
      await tester.enterText(nameField, 'Arroz Especial Renovado');
      tester.binding.focusManager.primaryFocus?.unfocus();
      await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
      await tester.pumpAndSettle();

      final userRecipes = dishRepo.recipes
          .where((dish) => dish.isUserRecipe)
          .toList();
      expect(userRecipes, hasLength(1));
      expect(userRecipes.single.id, 'user-edit-1');
      expect(userRecipes.single.name, 'Arroz Especial Renovado');
      expect(userRecipes.single.category, 'granos');
      expect(userRecipes.single.servings, 4);
      expect(userRecipes.single.steps, ['Paso original.']);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}

class _FakePantryRepo implements PantryRepository {
  _FakePantryRepo(List<PantryItem> initial) : items = List.of(initial);
  final List<PantryItem> items;

  @override
  Future<List<PantryItem>> getAll() async => List.of(items);

  @override
  Future<void> save(PantryItem item) async {
    items.removeWhere((e) => e.id == item.id);
    items.add(item);
  }

  @override
  Future<void> delete(String id) async =>
      items.removeWhere((e) => e.id == id);

  @override
  Future<void> restoreDeleted(String id) async {}
}

class _FakeDishRepo implements DishRepository {
  _FakeDishRepo(List<Dish> initial) : recipes = List.of(initial);
  final List<Dish> recipes;
  static const _rice = CatalogIngredient(
    id: 'rice',
    name: 'arroz',
    category: 'granos',
    defaultUnit: 'kg',
    source: 'seed',
    translations: {'en': 'rice'},
  );

  @override
  Future<List<Dish>> getAll() async => List.of(recipes);

  @override
  Future<Map<String, String>> getAliases() async => const {};

  @override
  Future<List<AssumedBasic>> getAssumedBasics() async => const [];

  @override
  Future<void> setAssumedBasic(String ingredientId, bool enabled) async {}

  @override
  Future<List<CatalogIngredient>> getIngredientCatalog() async => const [_rice];

  @override
  Future<List<CatalogIngredient>> findIngredientMatches(String query) async =>
      const [_rice];

  @override
  Future<List<CatalogIngredient>> findSimilarIngredients(String query) async =>
      const [];

  @override
  Future<CatalogIngredient> createUserIngredient({
    required String name,
    required String category,
    required String defaultUnit,
    List<String> aliases = const [],
  }) async => CatalogIngredient(
    id: name,
    name: name,
    category: category,
    defaultUnit: defaultUnit,
    source: 'user',
  );

  @override
  Future<void> saveUserRecipe(Dish recipe) async {
    if (!recipe.isUserRecipe) {
      throw StateError('Seed recipes are read-only.');
    }
    recipes.removeWhere((value) => value.id == recipe.id);
    recipes.add(recipe);
  }

  @override
  Future<void> deleteUserRecipe(String id) async =>
      recipes.removeWhere((r) => r.id == id);

  @override
  Future<void> restoreUserRecipe(String id) async {}

  @override
  Future<void> setDishFavorite(String id, bool isFavorite) async {}
}
