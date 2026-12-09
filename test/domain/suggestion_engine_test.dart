import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/services/suggestion_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = SuggestionEngine();
  final dishes = [
    const Dish(
      id: 'mangu',
      name: 'Mangú',
      meal: 'desayuno',
      ingredients: [
        DishIngredient(name: 'plátanos verdes'),
        DishIngredient(name: 'cebolla'),
        DishIngredient(name: 'sal'),
      ],
      steps: [],
    ),
    const Dish(
      id: 'sancocho',
      name: 'Sancocho',
      meal: 'almuerzo',
      ingredients: [
        DishIngredient(name: 'auyama'),
        DishIngredient(name: 'yuca'),
        DishIngredient(name: 'sal'),
      ],
      steps: [],
    ),
    const Dish(
      id: 'tostones',
      name: 'Tostones',
      meal: 'cena',
      ingredients: [
        DishIngredient(name: 'plátanos verdes'),
        DishIngredient(name: 'aceite'),
      ],
      steps: [],
    ),
  ];

  test('scores inventory coverage and normalizes Dominican aliases', () {
    final matches = engine.rank(
      dishes: dishes,
      pantryNames: ['calabaza', 'yuca', 'sal'],
      aliases: const {'calabaza': 'auyama'},
      at: DateTime(2026, 11, 30, 13),
    );

    final sancocho = matches.firstWhere((m) => m.dish.id == 'sancocho');
    expect(sancocho.percent, 100);
    expect(sancocho.missing, isEmpty);
  });

  test('selects recipes based on breakfast, lunch, and dinner time', () {
    expect(
      engine
          .rank(
            dishes: dishes,
            pantryNames: const [],
            aliases: const {},
            at: DateTime(2026, 11, 30, 8),
          )
          .map((m) => m.dish.id),
      contains('mangu'),
    );
    expect(
      engine
          .rank(
            dishes: dishes,
            pantryNames: const [],
            aliases: const {},
            at: DateTime(2026, 11, 30, 13),
          )
          .map((m) => m.dish.id),
      contains('sancocho'),
    );
    expect(
      engine
          .rank(
            dishes: dishes,
            pantryNames: const [],
            aliases: const {},
            at: DateTime(2026, 11, 30, 20),
          )
          .map((m) => m.dish.id),
      contains('tostones'),
    );
  });

  test(
    'one-missing filter excludes dishes with more than one missing item',
    () {
      final matches = engine.rank(
        dishes: dishes,
        pantryNames: ['plátanos verdes', 'cebolla'],
        aliases: const {},
        at: DateTime(2026, 11, 30, 8),
        onlyOneMissing: true,
      );

      final mangu = matches.firstWhere((m) => m.dish.id == 'mangu');
      expect(mangu.missing, {'sal'});
    },
  );

  test('explicit meal browse ignores the current time of day', () {
    const lunchOnly = Dish(
      id: 'lunch-only',
      name: 'Plato de almuerzo',
      meal: 'almuerzo',
      mealTypes: ['almuerzo'],
      ingredients: [DishIngredient(name: 'yuca')],
      steps: [],
    );

    final dinner = engine.rank(
      dishes: const [lunchOnly],
      pantryNames: const [],
      aliases: const {},
      at: DateTime(2026, 11, 30, 20),
    );
    expect(dinner, isEmpty);

    final browse = engine.rank(
      dishes: const [lunchOnly],
      pantryNames: const [],
      aliases: const {},
      at: DateTime(2026, 11, 30, 20),
      includeAllMeals: true,
    );
    expect(browse.map((m) => m.dish.id), contains('lunch-only'));
  });
}
