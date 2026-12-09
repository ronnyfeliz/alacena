import 'dart:math';

import '../models.dart';
import 'pantry_filter.dart';

class SuggestionEngine {
  const SuggestionEngine();

  static final RegExp _nonWordUnicode = RegExp(
    r'[^\p{L}\p{N} ]+',
    unicode: true,
  );
  static final RegExp _multiSpace = RegExp(r'\s+');
  static final Expando<Map<String, String>> _normalizedAliasCache =
      Expando<Map<String, String>>('normalizedAliases');

  static String _singularize(String clean) {
    if (clean.endsWith('es') && clean.length > 4) {
      return clean.substring(0, clean.length - 2);
    }
    if (clean.endsWith('s') && clean.length > 3) {
      return clean.substring(0, clean.length - 1);
    }
    return clean;
  }

  static Map<String, String> _resolveAliasLookup(Map<String, String> aliases) {
    if (aliases.isEmpty) return const {};
    final cached = _normalizedAliasCache[aliases];
    if (cached != null) return cached;
    final built = <String, String>{};
    for (final entry in aliases.entries) {
      final k = _singularize(_clean(entry.key));
      final v = _singularize(_clean(entry.value));
      if (k.isNotEmpty && v.isNotEmpty) {
        built[k] = v;
      }
    }
    _normalizedAliasCache[aliases] = built;
    return built;
  }

  String mealFor(DateTime time) {
    final hour = time.hour;
    if (hour < 11) return 'desayuno';
    if (hour < 12) return 'bocadillo';
    if (hour < 16) return 'almuerzo';
    if (hour < 19) return 'merienda';
    return 'cena';
  }

  String normalize(String value, Map<String, String> aliases) {
    final clean = _singularize(_clean(value));
    if (clean.isEmpty || aliases.isEmpty) return clean;
    final lookup = _resolveAliasLookup(aliases);
    return lookup[clean] ?? clean;
  }

  List<DishMatch> rank({
    required List<Dish> dishes,
    required Iterable<String> pantryNames,
    required Map<String, String> aliases,
    required DateTime at,
    bool onlyOneMissing = false,
    bool includeAllMeals = false,
  }) {
    final pantry = pantryNames.map((name) => normalize(name, aliases)).toSet();
    final meal = mealFor(at);
    final matches = <DishMatch>[];
    for (final dish in dishes) {
      try {
        final mealTypes = dish.mealTypes.isEmpty ? [dish.meal] : dish.mealTypes;
        final matchesMeal = mealTypes.any((m) {
          final v = m.toLowerCase();
          final isSnack = v == 'bocadillo' || v == 'snack' || v == 'merienda';
          final isAny = v == 'cualquier';
          final mealIsSnack = meal == 'bocadillo' || meal == 'merienda';
          return v == meal ||
              isAny ||
              (mealIsSnack && isSnack) ||
              v == 'bebida' ||
              v == 'postre';
        });
        if (!includeAllMeals && !matchesMeal) continue;
        final required = dish.ingredients
            .where((ingredient) => !ingredient.optional)
            .map((ingredient) => normalize(ingredient.name, aliases))
            .toSet();
        if (required.isEmpty) {
          matches.add(
            DishMatch(
              dish: dish,
              available: const {},
              missing: const {},
              percent: 0,
            ),
          );
          continue;
        }
        final available = required.intersection(pantry);
        final missing = required.difference(pantry);
        if (onlyOneMissing && missing.length > 1) continue;
        matches.add(
          DishMatch(
            dish: dish,
            available: available,
            missing: missing,
            percent: (available.length * 100 / required.length).round(),
          ),
        );
      } catch (_) {}
    }
    matches.sort((a, b) {
      final score = b.percent.compareTo(a.percent);
      if (score != 0) return score;
      final aHasImage = (a.dish.image ?? a.dish.photoPath) != null ? 0 : 1;
      final bHasImage = (b.dish.image ?? b.dish.photoPath) != null ? 0 : 1;
      return aHasImage != bHasImage
          ? aHasImage.compareTo(bHasImage)
          : a.dish.name.compareTo(b.dish.name);
    });
    return matches;
  }

  /// Selects the single most compatible dish ("Platillo Ideal") based on
  /// pantry match percentage, recipe completeness, missing ingredient count,
  /// user favorites, and visual availability.
  DishMatch? pickIdeal(
    List<DishMatch> candidates, {
    Set<String> favoriteIds = const {},
  }) {
    if (candidates.isEmpty) return null;
    final sorted = List<DishMatch>.of(candidates)
      ..sort((a, b) {
        final percentDiff = b.percent.compareTo(a.percent);
        if (percentDiff != 0) return percentDiff;

        final aHasIngredients = a.dish.ingredients.isNotEmpty ? 0 : 1;
        final bHasIngredients = b.dish.ingredients.isNotEmpty ? 0 : 1;
        if (aHasIngredients != bHasIngredients) {
          return aHasIngredients.compareTo(bHasIngredients);
        }

        final missingDiff = a.missing.length.compareTo(b.missing.length);
        if (missingDiff != 0) return missingDiff;

        final aFav = (favoriteIds.contains(a.dish.id) || a.dish.isFavorite)
            ? 0
            : 1;
        final bFav = (favoriteIds.contains(b.dish.id) || b.dish.isFavorite)
            ? 0
            : 1;
        if (aFav != bFav) return aFav.compareTo(bFav);

        final availableDiff = b.available.length.compareTo(a.available.length);
        if (availableDiff != 0) return availableDiff;

        final aHasImage = (a.dish.image ?? a.dish.photoPath) != null ? 0 : 1;
        final bHasImage = (b.dish.image ?? b.dish.photoPath) != null ? 0 : 1;
        if (aHasImage != bHasImage) return aHasImage.compareTo(bHasImage);

        return a.dish.name.compareTo(b.dish.name);
      });
    return sorted.first;
  }

  /// Selects a truly random eligible dish ("Platillo Aleatorio"), completely
  /// independent of compatibility ranking. Respects all mandatory filters
  /// already applied to [candidates] and avoids consecutive repetitions via
  /// [recentIds] and [lastDishId].
  DishMatch? pickRandom(
    List<DishMatch> candidates, {
    Set<String> recentIds = const {},
    String? lastDishId,
    Set<String> excludedIds = const {},
    Random? random,
  }) {
    final eligible = excludedIds.isEmpty
        ? candidates
        : candidates
              .where((match) => !excludedIds.contains(match.dish.id))
              .toList();
    if (eligible.isEmpty) return null;
    if (eligible.length == 1) return eligible.first;

    var pool = eligible
        .where((match) => !recentIds.contains(match.dish.id))
        .toList();

    if (pool.isEmpty && lastDishId != null) {
      pool = eligible.where((match) => match.dish.id != lastDishId).toList();
    }
    if (pool.isEmpty) {
      pool = eligible;
    }

    final rng = random ?? Random();
    return pool[rng.nextInt(pool.length)];
  }

  static String _clean(String value) {
    final folded = normalizePantrySearchText(value);
    if (folded.isEmpty) return '';
    return folded
        .replaceAll(_nonWordUnicode, ' ')
        .replaceAll(_multiSpace, ' ')
        .trim();
  }
}
