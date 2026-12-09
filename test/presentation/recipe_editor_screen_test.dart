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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('recipe editor saves a recipe and validates required content', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final repository = _RecipeRepository();
    await tester.pumpWidget(
      MaterialApp(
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
                    builder: (_) => ProviderScope(
                      overrides: [
                        dishRepositoryProvider.overrideWithValue(repository),
                      ],
                      child: const RecipeEditorScreen(),
                    ),
                  ),
                ),
                child: const Text('Open editor'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open editor'));
    await tester.pumpAndSettle();

    expect(find.text('Nueva receta'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Revisa los campos marcados.'), findsOneWidget);
    expect(
      (await repository.getAll()).where((dish) => dish.isUserRecipe),
      isEmpty,
    );

    final name = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.labelText == 'Nombre',
    );
    await tester.enterText(name, 'Arroz de la casa');
    final search = find.byWidgetPredicate(
      (widget) =>
          widget is TextField &&
          widget.decoration?.labelText == 'Buscar ingrediente',
    );
    await tester.enterText(search, 'arroz');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final ingredientChip = find.byType(ActionChip).first;
    await tester.ensureVisible(ingredientChip);
    await tester.tap(ingredientChip);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final step = find.byWidgetPredicate(
      (widget) =>
          widget is TextField && widget.decoration?.hintText == 'Receta',
    );
    await tester.ensureVisible(step);
    await tester.enterText(step, 'Cocinar hasta que esté listo.');
    tester.binding.focusManager.primaryFocus?.unfocus();
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();

    final recipes = (await repository.getAll())
        .where((dish) => dish.isUserRecipe)
        .toList();
    expect(recipes, hasLength(1));
    expect(recipes.single.name, 'Arroz de la casa');
    expect(recipes.single.ingredients.single.name, isNotEmpty);
    expect(recipes.single.steps, ['Cocinar hasta que esté listo.']);
  });
}

class _RecipeRepository implements DishRepository {
  final List<Dish> recipes = [];
  final CatalogIngredient rice = const CatalogIngredient(
    id: 'rice',
    name: 'arroz',
    category: 'granos',
    defaultUnit: 'kg',
    source: 'seed',
    translations: {'en': 'rice'},
  );

  @override
  Future<List<Dish>> getAll() async => recipes;

  @override
  Future<Map<String, String>> getAliases() async => const {};

  @override
  Future<List<AssumedBasic>> getAssumedBasics() async => const [];

  @override
  Future<void> setAssumedBasic(String ingredientId, bool enabled) async {}

  @override
  Future<List<CatalogIngredient>> getIngredientCatalog() async => [rice];

  @override
  Future<List<CatalogIngredient>> findIngredientMatches(String query) async => [
    rice,
  ];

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
    recipes.removeWhere((value) => value.id == recipe.id);
    recipes.add(recipe);
  }

  @override
  Future<void> deleteUserRecipe(String id) async {
    recipes.removeWhere((recipe) => recipe.id == id);
  }

  @override
  Future<void> restoreUserRecipe(String id) async {}

  @override
  Future<void> setDishFavorite(String id, bool isFavorite) async {
    final index = recipes.indexWhere((dish) => dish.id == id);
    if (index == -1) return;
    final dish = recipes[index];
    recipes[index] = Dish(
      id: dish.id,
      name: dish.name,
      meal: dish.meal,
      ingredients: dish.ingredients,
      steps: dish.steps,
      source: dish.source,
      image: dish.image,
      photoPath: dish.photoPath,
      description: dish.description,
      mealTypes: dish.mealTypes,
      category: dish.category,
      imageSource: dish.imageSource,
      imageUrl: dish.imageUrl,
      servings: dish.servings,
      prepMinutes: dish.prepMinutes,
      cookMinutes: dish.cookMinutes,
      difficulty: dish.difficulty,
      note: dish.note,
      isFavorite: isFavorite,
      content: dish.content,
    );
  }
}
