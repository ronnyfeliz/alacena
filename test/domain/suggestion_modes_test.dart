import 'dart:math';

import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/services/suggestion_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = SuggestionEngine();

  DishMatch makeMatch(
    String id,
    String name, {
    required int percent,
    int availableCount = 1,
    int missingCount = 1,
    bool isFavorite = false,
  }) {
    final ingredients = <DishIngredient>[
      for (var i = 0; i < availableCount + missingCount; i++)
        DishIngredient(name: 'ing_$i'),
    ];
    return DishMatch(
      dish: Dish(
        id: id,
        name: name,
        meal: 'almuerzo',
        ingredients: ingredients,
        steps: const ['Paso 1'],
        isFavorite: isFavorite,
      ),
      available: {for (var i = 0; i < availableCount; i++) 'ing_$i'},
      missing: {
        for (var i = availableCount; i < availableCount + missingCount; i++)
          'ing_$i',
      },
      percent: percent,
    );
  }

  test('pickIdeal always prioritizes the highest compatibility match', () {
    final candidates = [
      makeMatch('d1', 'Pollo Guisado', percent: 40, availableCount: 2, missingCount: 3),
      makeMatch('d2', 'Moro de Guandules', percent: 90, availableCount: 9, missingCount: 1),
      makeMatch('d3', 'Mangú', percent: 65, availableCount: 2, missingCount: 1),
    ];

    final ideal = engine.pickIdeal(candidates);
    expect(ideal, isNotNull);
    expect(ideal!.dish.id, 'd2');
  });

  test('pickIdeal breaks equal-percent ties using fewer missing ingredients and favorites', () {
    final candidates = [
      makeMatch('d1', 'Dish A', percent: 80, availableCount: 4, missingCount: 2),
      makeMatch('d2', 'Dish B', percent: 80, availableCount: 4, missingCount: 1),
      makeMatch('d3', 'Dish C', percent: 80, availableCount: 4, missingCount: 1, isFavorite: true),
    ];

    final ideal = engine.pickIdeal(candidates);
    expect(ideal!.dish.id, 'd3');
  });

  test('pickRandom selects across all eligible matches, not only the highest percent', () {
    final candidates = [
      makeMatch('top', 'Top Match', percent: 100, availableCount: 5, missingCount: 0),
      makeMatch('mid', 'Mid Match', percent: 50, availableCount: 2, missingCount: 2),
      makeMatch('low', 'Low Match', percent: 20, availableCount: 1, missingCount: 4),
      makeMatch('zero', 'Zero Match', percent: 0, availableCount: 0, missingCount: 3),
    ];

    final rng = Random(42);
    final seenIds = <String>{};
    for (var i = 0; i < 40; i++) {
      final picked = engine.pickRandom(candidates, random: rng);
      expect(picked, isNotNull);
      seenIds.add(picked!.dish.id);
    }

    // Must not be stuck on 'top' (100% match).
    expect(seenIds, containsAll(<String>['top', 'mid', 'low', 'zero']));
  });

  test('pickRandom avoids consecutive repetitions and respects exclusions', () {
    final candidates = [
      makeMatch('a', 'A', percent: 90),
      makeMatch('b', 'B', percent: 50),
      makeMatch('c', 'C', percent: 10),
    ];

    final recent = <String>{};
    String? lastId;
    final rng = Random(7);
    final sequence = <String>[];

    for (var i = 0; i < 6; i++) {
      final picked = engine.pickRandom(
        candidates,
        recentIds: recent,
        lastDishId: lastId,
        random: rng,
      )!;
      if (lastId != null) {
        expect(picked.dish.id, isNot(lastId));
      }
      sequence.add(picked.dish.id);
      if (recent.length >= candidates.length) {
        recent.clear();
      }
      recent.add(picked.dish.id);
      lastId = picked.dish.id;
    }

    // First 3 picks should cover all 3 distinct items before repeating.
    expect(sequence.take(3).toSet(), hasLength(3));

    // Mandatory exclusions are respected.
    final filteredPick = engine.pickRandom(
      candidates,
      excludedIds: const {'a', 'b'},
      random: rng,
    );
    expect(filteredPick?.dish.id, 'c');
  });
}
