import '../models.dart';

/// Broad gastronomic profile for beverages in the catalog.
enum DrinkProfile {
  hotCoffeeChocolate,
  herbalTea,
  citrusFresh,
  tropicalSmoothie,
  earthyJuice,
  festiveLiqueur,
}

/// Typed gastronomic reason explaining why a dish and drink pair well together.
enum PairingReason {
  citrusBalancesSavoryAndFried,
  citrusEnhancesSeafood,
  warmCoffeeChocolateWithBreakfast,
  warmCoffeeChocolateWithDessert,
  herbalTeaWithLightOrSoup,
  creamySmoothieWithSavoryOrBreakfast,
  earthyJuiceWithBalancedMeal,
  festiveDrinkWithDessertOrRoast,
  generalRefreshingPairing,
}

/// A scored gastronomic pairing recommendation.
class PairingRecommendation {
  const PairingRecommendation({
    required this.dish,
    required this.reason,
    required this.score,
  });

  final Dish dish;
  final PairingReason reason;
  final int score;
}

/// Bidirectional gastronomic pairing engine connecting dishes and beverages.
class PairingEngine {
  const PairingEngine();

  /// Returns `true` if [dish] represents a beverage.
  bool isDrink(Dish dish) {
    final meal = dish.meal.toLowerCase();
    final cat = (dish.category ?? '').toLowerCase();
    final types = dish.mealTypes.map((e) => e.toLowerCase());
    return meal == 'bebida' ||
        cat.contains('bebida') ||
        types.contains('bebida');
  }

  /// Returns `true` if [dish] is a standalone food dish eligible for pairings
  /// (excluding beverages and sub-components like raw ingredients or fillings).
  bool isFoodDish(Dish dish) {
    if (isDrink(dish)) return false;
    final cat = _fold(dish.category ?? '');
    if (cat == 'ingredientes' || cat == 'rellenos') return false;
    final meal = dish.meal.toLowerCase();
    return meal == 'desayuno' ||
        meal == 'almuerzo' ||
        meal == 'comida' ||
        meal == 'cena' ||
        meal == 'merienda' ||
        meal == 'bocadillo' ||
        meal == 'snack' ||
        meal == 'postre' ||
        meal == 'cualquier';
  }

  /// Classifies a beverage [drink] into its primary gastronomic [DrinkProfile].
  DrinkProfile classifyDrink(Dish drink) {
    final text = _searchableText(drink);
    if (_containsAny(text, const [
      'ponche crema',
      'ponche navideno',
      'christmas',
      'eggnog',
      'gaviao',
      'guavaberry',
      'licor',
      'liqueur',
      'mamajuana',
      'coctel',
      'cocktail',
      'ponche de ciruela',
      'ponche de frutas',
      'ponche de chocolate',
      'ponche vegano',
      'ponche cafe',
      'ron',
    ])) {
      return DrinkProfile.festiveLiqueur;
    }
    if (_containsAny(text, const [
      'cafe',
      'coffee',
      'latte',
      'chocolate',
      'cocoa',
      'cacao',
      'avena',
      'oatmeal',
      'ponche desayuno',
    ])) {
      return DrinkProfile.hotCoffeeChocolate;
    }
    if (_containsAny(text, const [
      'te ',
      'tea',
      'lemongrass',
      'limoncillo',
      'jengibre',
      'ginger',
      'tizana',
      'menta',
      'infusion',
      'manzanilla',
    ])) {
      return DrinkProfile.herbalTea;
    }
    if (_containsAny(text, const [
      'batida',
      'batido',
      'milkshake',
      'shake',
      'champola',
      'morir sonando',
      'zapote',
      'lechosa',
      'papaya',
      'guineo',
      'banana',
      'nispero',
      'granadillo',
      'guanabana',
    ])) {
      return DrinkProfile.tropicalSmoothie;
    }
    if (_containsAny(text, const [
      'remolacha',
      'beetroot',
      'zanahoria',
      'carrot',
      'jagua',
      'genipa',
    ])) {
      return DrinkProfile.earthyJuice;
    }
    return DrinkProfile.citrusFresh;
  }

  /// Recommends the best beverage(s) to accompany a food [dish].
  List<PairingRecommendation> recommendDrinksForDish(
    Dish dish,
    List<Dish> allDishes, {
    required String Function(String, Map<String, String>) normalize,
    required Iterable<String> pantryNames,
    required Map<String, String> aliases,
    int limit = 1,
  }) {
    if (!isFoodDish(dish)) return const [];
    final drinks = allDishes
        .where((candidate) => candidate.id != dish.id && isDrink(candidate))
        .toList();
    if (drinks.isEmpty) return const [];

    final normalizedPantry = pantryNames
        .map((name) => normalize(name, aliases))
        .toSet();
    final scored = <PairingRecommendation>[];
    for (final drink in drinks) {
      final (gastronomicScore, reason) = _scorePairing(
        food: dish,
        drink: drink,
      );
      if (gastronomicScore <= 0) continue;
      final pantryBonus = _pantryBonus(
        drink,
        normalizedPantry: normalizedPantry,
        normalize: normalize,
        aliases: aliases,
      );
      final imageBonus = (drink.photoPath ?? drink.image ?? '').isNotEmpty
          ? 3
          : 0;
      scored.add(
        PairingRecommendation(
          dish: drink,
          reason: reason,
          score: gastronomicScore + pantryBonus + imageBonus,
        ),
      );
    }

    scored.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return a.dish.name.compareTo(b.dish.name);
    });
    return scored.take(limit).toList();
  }

  /// Recommends the best food dish(es) to accompany a [drink].
  List<PairingRecommendation> recommendDishesForDrink(
    Dish drink,
    List<Dish> allDishes, {
    required String Function(String, Map<String, String>) normalize,
    required Iterable<String> pantryNames,
    required Map<String, String> aliases,
    int limit = 3,
  }) {
    if (!isDrink(drink)) return const [];
    final foods = allDishes
        .where((candidate) => candidate.id != drink.id && isFoodDish(candidate))
        .toList();
    if (foods.isEmpty) return const [];

    final normalizedPantry = pantryNames
        .map((name) => normalize(name, aliases))
        .toSet();
    final scored = <PairingRecommendation>[];
    for (final food in foods) {
      final (gastronomicScore, reason) = _scorePairing(
        food: food,
        drink: drink,
      );
      if (gastronomicScore <= 0) continue;
      final pantryBonus = _pantryBonus(
        food,
        normalizedPantry: normalizedPantry,
        normalize: normalize,
        aliases: aliases,
      );
      final imageBonus = (food.photoPath ?? food.image ?? '').isNotEmpty
          ? 3
          : 0;
      scored.add(
        PairingRecommendation(
          dish: food,
          reason: reason,
          score: gastronomicScore + pantryBonus + imageBonus,
        ),
      );
    }

    scored.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return a.dish.name.compareTo(b.dish.name);
    });

    // Diversify top recommendations slightly when multiple dishes share the
    // exact same base family (e.g. avoid listing 3 variants of the same dish).
    final selected = <PairingRecommendation>[];
    final usedParentIds = <String>{};
    for (final candidate in scored) {
      if (selected.length >= limit) break;
      final familyKey = candidate.dish.parentDishId ?? candidate.dish.id;
      if (usedParentIds.contains(familyKey) && scored.length > limit) {
        continue;
      }
      usedParentIds.add(familyKey);
      selected.add(candidate);
    }
    return selected;
  }

  (int, PairingReason) _scorePairing({
    required Dish food,
    required Dish drink,
  }) {
    final profile = classifyDrink(drink);
    final foodText = _searchableText(food);
    final meal = food.meal.toLowerCase();
    final cat = _fold(food.category ?? '');

    final isBreakfast =
        meal == 'desayuno' ||
        cat.contains('desayuno') ||
        _containsAny(foodText, const [
          'mangu',
          'avena',
          'huevo',
          'tortilla',
          'panqueque',
          'tostada',
        ]);
    final isDessert =
        meal == 'postre' ||
        cat.contains('postre') ||
        _containsAny(foodText, const [
          'dulce',
          'bizcocho',
          'flan',
          'pudin',
          'majarete',
          'jalao',
          'helado',
          'chaca',
          'arroz con leche',
          'postre',
        ]);
    final isSnackOrFried =
        meal == 'bocadillo' ||
        meal == 'merienda' ||
        meal == 'snack' ||
        cat.contains('bocadillo') ||
        _containsAny(foodText, const [
          'pastelito',
          'empanada',
          'quipe',
          'kipe',
          'bollito',
          'croqueta',
          'yaniqueque',
          'toston',
          'fritura',
          'arepita',
          'chicharron',
        ]);
    final isSeafood = _containsAny(foodText, const [
      'pescado',
      'camaron',
      'marisco',
      'bacalao',
      'arenque',
      'lamb',
      'cangrejo',
      'pulpo',
      'atun',
      'salmon',
      'tilapia',
      'chillo',
    ]);
    final isSavoryLunch =
        meal == 'almuerzo' ||
        meal == 'comida' ||
        cat.contains('almuerzo') ||
        _containsAny(foodText, const [
          'locrio',
          'moro',
          'arroz',
          'pollo',
          'carne',
          'cerdo',
          'res',
          'chivo',
          'chuleta',
          'guisad',
          'caldero',
          'pasta',
        ]);
    final isSoup =
        cat.contains('sopa') ||
        _containsAny(foodText, const [
          'sopa',
          'sancocho',
          'asopao',
          'caldo',
          'mondongo',
          'crema de',
        ]);
    final isLightDinnerOrSalad =
        meal == 'cena' ||
        cat.contains('cena') ||
        _containsAny(foodText, const ['ensalada', 'yuca con cebolla', 'ligera']);

    var score = 0;
    var reason = PairingReason.generalRefreshingPairing;

    switch (profile) {
      case DrinkProfile.hotCoffeeChocolate:
        if (isBreakfast) {
          score += 55;
          reason = PairingReason.warmCoffeeChocolateWithBreakfast;
        } else if (isDessert) {
          score += 50;
          reason = PairingReason.warmCoffeeChocolateWithDessert;
        } else if (isSnackOrFried) {
          score += 38;
          reason = PairingReason.warmCoffeeChocolateWithBreakfast;
        } else if (isLightDinnerOrSalad && !isSeafood) {
          score += 24;
          reason = PairingReason.warmCoffeeChocolateWithBreakfast;
        } else {
          score -= 10;
        }

      case DrinkProfile.herbalTea:
        if (isLightDinnerOrSalad || isSoup) {
          score += 55;
          reason = PairingReason.herbalTeaWithLightOrSoup;
        } else if (isBreakfast || isDessert) {
          score += 42;
          reason = PairingReason.herbalTeaWithLightOrSoup;
        } else if (isSnackOrFried) {
          score += 34;
          reason = PairingReason.herbalTeaWithLightOrSoup;
        } else if (isSavoryLunch) {
          score += 22;
          reason = PairingReason.herbalTeaWithLightOrSoup;
        }

      case DrinkProfile.citrusFresh:
        if (isSeafood) {
          score += 62;
          reason = PairingReason.citrusEnhancesSeafood;
        } else if (isSavoryLunch || isSnackOrFried) {
          score += 56;
          reason = PairingReason.citrusBalancesSavoryAndFried;
        } else if (isLightDinnerOrSalad) {
          score += 44;
          reason = PairingReason.citrusBalancesSavoryAndFried;
        } else if (isSoup) {
          score += 38;
          reason = PairingReason.citrusBalancesSavoryAndFried;
        } else if (isBreakfast) {
          score += 24;
          reason = PairingReason.generalRefreshingPairing;
        } else if (isDessert) {
          score += 10;
          reason = PairingReason.generalRefreshingPairing;
        }

      case DrinkProfile.tropicalSmoothie:
        if (isSnackOrFried) {
          score += 56;
          reason = PairingReason.creamySmoothieWithSavoryOrBreakfast;
        } else if (isBreakfast) {
          score += 52;
          reason = PairingReason.creamySmoothieWithSavoryOrBreakfast;
        } else if (isLightDinnerOrSalad) {
          score += 40;
          reason = PairingReason.creamySmoothieWithSavoryOrBreakfast;
        } else if (isSavoryLunch && !isSeafood && !isSoup) {
          score += 28;
          reason = PairingReason.creamySmoothieWithSavoryOrBreakfast;
        } else {
          score -= 5;
        }

      case DrinkProfile.earthyJuice:
        if (isLightDinnerOrSalad || isSavoryLunch) {
          score += 54;
          reason = PairingReason.earthyJuiceWithBalancedMeal;
        } else if (isBreakfast || isSnackOrFried) {
          score += 44;
          reason = PairingReason.earthyJuiceWithBalancedMeal;
        } else if (isSoup) {
          score += 30;
          reason = PairingReason.earthyJuiceWithBalancedMeal;
        }

      case DrinkProfile.festiveLiqueur:
        if (isDessert) {
          score += 58;
          reason = PairingReason.festiveDrinkWithDessertOrRoast;
        } else if (_containsAny(foodText, const [
          'cerdo',
          'pavo',
          'horneado',
          'asado',
          'pastel en hoja',
          'moro',
          'locrio',
          'lasana',
        ])) {
          score += 52;
          reason = PairingReason.festiveDrinkWithDessertOrRoast;
        } else if (isSnackOrFried) {
          score += 38;
          reason = PairingReason.festiveDrinkWithDessertOrRoast;
        } else if (isSavoryLunch) {
          score += 24;
          reason = PairingReason.festiveDrinkWithDessertOrRoast;
        }
    }

    // Subtle complementary ingredient affinity bonus.
    final drinkText = _searchableText(drink);
    if (_containsAny(drinkText, const ['pina', 'limon', 'naranja', 'chinola']) &&
        _containsAny(foodText, const ['cerdo', 'pescado', 'pollo', 'camaron'])) {
      score += 6;
    }
    if (_containsAny(drinkText, const ['canela', 'vainilla', 'leche', 'cacao']) &&
        _containsAny(foodText, const ['canela', 'vainilla', 'leche', 'pan', 'platano'])) {
      score += 6;
    }
    if (_containsAny(drinkText, const ['jengibre', 'limoncillo', 'menta']) &&
        _containsAny(foodText, const ['pollo', 'sopa', 'ensalada', 'pescado'])) {
      score += 6;
    }

    return (score, reason);
  }

  int _pantryBonus(
    Dish candidate, {
    required Set<String> normalizedPantry,
    required String Function(String, Map<String, String>) normalize,
    required Map<String, String> aliases,
  }) {
    if (normalizedPantry.isEmpty) return 0;
    final required = candidate.ingredients
        .where((i) => !i.optional)
        .map((i) => normalize(i.name, aliases))
        .toSet();
    if (required.isEmpty) return 0;
    final available = required.intersection(normalizedPantry).length;
    return (available * 20 / required.length).round();
  }

  static String _searchableText(Dish dish) => _fold(
    [
      dish.localizedName('es'),
      dish.name,
      dish.description,
      dish.category ?? '',
      ...dish.ingredients.map((i) => i.name),
    ].join(' '),
  );

  static bool _containsAny(String text, List<String> keywords) =>
      keywords.any(text.contains);

  static String _fold(String value) {
    var result = value.toLowerCase();
    const replacements = {
      'á': 'a',
      'à': 'a',
      'ä': 'a',
      'é': 'e',
      'è': 'e',
      'ë': 'e',
      'í': 'i',
      'ì': 'i',
      'ï': 'i',
      'ó': 'o',
      'ò': 'o',
      'ö': 'o',
      'ú': 'u',
      'ù': 'u',
      'ü': 'u',
      'ñ': 'n',
    };
    replacements.forEach((k, v) => result = result.replaceAll(k, v));
    return result;
  }
}
