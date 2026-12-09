import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/ext_localizations.dart';
import 'pantry_filter.dart';

/// Structured food categories for organizing Assumed Basics and pantry foods
/// consistently across the app.
enum AssumedFoodCategory {
  fruits,
  vegetables,
  meats,
  seafood,
  dairy,
  grains,
  legumes,
  bakery,
  oils,
  seasonings,
  beverages,
  other,
}

extension AssumedFoodCategoryX on AssumedFoodCategory {
  String get extKey => switch (this) {
    AssumedFoodCategory.fruits => 'fgFrutas',
    AssumedFoodCategory.vegetables => 'assumedCatVegetables',
    AssumedFoodCategory.meats => 'fgCarnes',
    AssumedFoodCategory.seafood => 'fgPescadosMariscos',
    AssumedFoodCategory.dairy => 'assumedCatDairy',
    AssumedFoodCategory.grains => 'fgCerealesGranos',
    AssumedFoodCategory.legumes => 'fgLegumbres',
    AssumedFoodCategory.bakery => 'assumedCatBakery',
    AssumedFoodCategory.oils => 'assumedCatOils',
    AssumedFoodCategory.seasonings => 'fgCondimentosEspecias',
    AssumedFoodCategory.beverages => 'fgBebidas',
    AssumedFoodCategory.other => 'assumedCatOther',
  };

  String localizedLabel(ExtL10n ext) => ext.tr(extKey);

  IconData get icon => switch (this) {
    AssumedFoodCategory.fruits => Icons.eco_outlined,
    AssumedFoodCategory.vegetables => Icons.spa_outlined,
    AssumedFoodCategory.meats => Icons.set_meal_outlined,
    AssumedFoodCategory.seafood => Icons.phishing_outlined,
    AssumedFoodCategory.dairy => Icons.egg_alt_outlined,
    AssumedFoodCategory.grains => Icons.grain_outlined,
    AssumedFoodCategory.legumes => Icons.scatter_plot_outlined,
    AssumedFoodCategory.bakery => Icons.bakery_dining_outlined,
    AssumedFoodCategory.oils => Icons.opacity_outlined,
    AssumedFoodCategory.seasonings => Icons.soup_kitchen_outlined,
    AssumedFoodCategory.beverages => Icons.local_cafe_outlined,
    AssumedFoodCategory.other => Icons.inventory_2_outlined,
  };

  Color get color => switch (this) {
    AssumedFoodCategory.fruits => const Color(0xFFE65100),
    AssumedFoodCategory.vegetables => AppTheme.avocado,
    AssumedFoodCategory.meats => AppTheme.terracotta,
    AssumedFoodCategory.seafood => const Color(0xFF0077B6),
    AssumedFoodCategory.dairy => AppTheme.innovatechBlue,
    AssumedFoodCategory.grains => const Color(0xFFB26A00),
    AssumedFoodCategory.legumes => const Color(0xFF6D4C41),
    AssumedFoodCategory.bakery => const Color(0xFFD84315),
    AssumedFoodCategory.oils => const Color(0xFFAF8000),
    AssumedFoodCategory.seasonings => const Color(0xFF7B1FA2),
    AssumedFoodCategory.beverages => const Color(0xFF00838F),
    AssumedFoodCategory.other => const Color(0xFF546E7A),
  };
}

/// Deterministically classifies a food/ingredient into [AssumedFoodCategory]
/// combining ingredient name semantics with its stored catalog category.
AssumedFoodCategory classifyAssumedFoodCategory({
  required String name,
  String? rawCategory,
}) {
  final n = normalizePantrySearchText(name);
  final words = n.isEmpty ? const <String>[] : n.split(' ');
  final c = normalizePantrySearchText(rawCategory ?? '');

  bool hasWord(Set<String> candidates) => words.any(candidates.contains);
  bool hasPrefix(List<String> prefixes) =>
      words.any((w) => prefixes.any(w.startsWith));
  bool hasPhrase(List<String> phrases) => phrases.any(
    (p) => n == p || n.startsWith('$p ') || n.endsWith(' $p') || n.contains(' $p '),
  );

  // 1. Aceites y grasas
  if (hasWord(const {'aceite', 'aceites', 'manteca', 'margarina', 'mantequilla'})) {
    return AssumedFoodCategory.oils;
  }

  // 2. Pescados y mariscos
  if (hasWord(const {'arenque', 'atun', 'bacalao', 'pescado', 'salmon', 'tilapia', 'mero', 'chillo'}) ||
      hasPrefix(const ['camaron', 'sardin', 'marisc', 'langost', 'calamar']) ||
      c == 'pescados' ||
      c == 'pescados y mariscos') {
    return AssumedFoodCategory.seafood;
  }

  // 3. Carnes
  if (hasWord(const {'pollo', 'res', 'cerdo', 'chivo', 'jamon', 'longaniza', 'salami', 'chicharron', 'pavo', 'tocino', 'carne', 'panceta'}) ||
      hasPrefix(const ['chuleta', 'salchich', 'molleja', 'costilla', 'pechuga']) ||
      c == 'carnes') {
    return AssumedFoodCategory.meats;
  }

  // 4. Legumbres
  if (hasPrefix(const ['habichuel', 'guandul', 'guisante', 'haba', 'lentej', 'garbanz', 'frijol', 'alubia']) ||
      hasWord(const {'soja', 'soya'}) ||
      c == 'legumbres') {
    return AssumedFoodCategory.legumes;
  }

  // 5. Panadería y harinas
  if (hasWord(const {'pan', 'panes', 'bizcocho', 'casabe', 'levadura', 'masa'}) ||
      hasPrefix(const ['harina', 'galleta', 'tostada']) ||
      c == 'panaderia' ||
      c == 'panaderia y harinas' ||
      c == 'panaderia y cereales') {
    return AssumedFoodCategory.bakery;
  }

  // 6. Cereales y granos
  if (hasWord(const {'arroz', 'avena', 'maiz', 'trigo', 'cremola', 'quinoa', 'cebada', 'granola'}) ||
      hasPrefix(const ['espaguet', 'fideo', 'macarron', 'pasta', 'cereal']) ||
      hasPhrase(const ['palomitas de maiz']) ||
      (c == 'granos' && !hasPhrase(const ['palomitas de maiz'])) ||
      c == 'cereales y granos') {
    if (!n.contains('palomitas')) {
      return AssumedFoodCategory.grains;
    }
  }

  // 7. Bebidas
  if (hasWord(const {'agua', '911', 'cerveza', 'ensure', 'gatorade', 'ron', 'sprite', 'vino', 'vive100', 'vodka', 'cafe', 'te', 'refresco', 'malta'}) ||
      hasPhrase(const ['7 up', 'coca cola', 'choco rica', 'four loko', 'kola real', 'red rock']) ||
      hasPrefix(const ['jugo', 'malta', 'cerveza']) ||
      c == 'bebidas') {
    return AssumedFoodCategory.beverages;
  }

  // 8. Lácteos y derivados
  if (hasWord(const {'leche', 'queso', 'quesos', 'yogurt', 'yogur', 'nata', 'requeson', 'huevo', 'huevos'}) ||
      hasPhrase(const ['crema de leche']) ||
      c == 'lacteos' ||
      c == 'lacteos y derivados') {
    return AssumedFoodCategory.dairy;
  }

  // 9. Condimentos y especias
  if (hasWord(const {'sal', 'azucar', 'miel', 'melaza', 'jalea', 'canela', 'oregano', 'pimienta', 'vainilla', 'jengibre', 'vinagre', 'ketchup', 'mayonesa', 'aderezo', 'mostaza', 'comino', 'curcuma', 'laurel', 'pimenton', 'sazon', 'sopita', 'salsa', 'salsas', 'sofrito', 'caldo'}) ||
      hasPhrase(const ['clavo dulce', 'nuez moscada']) ||
      c == 'condimentos' ||
      c == 'especias' ||
      c == 'condimentos y especias') {
    return AssumedFoodCategory.seasonings;
  }

  // 10. Frutas
  if (hasWord(const {'chinola', 'maracuya', 'limon', 'limones', 'lima', 'mandarina', 'naranja', 'fresa', 'fresas', 'melon', 'sandia', 'zapote', 'guineo', 'banana', 'pina', 'mango', 'lechosa', 'papaya', 'pasas', 'coco', 'kiwi'}) ||
      hasPrefix(const ['manzan', 'pera', 'uva', 'cerez']) ||
      c == 'frutas') {
    return AssumedFoodCategory.fruits;
  }

  // 11. Vegetales y verduras
  if (hasWord(const {'aji', 'ajies', 'pimiento', 'pimientos', 'ajo', 'ajos', 'apio', 'auyama', 'calabaza', 'batata', 'berenjena', 'cebolla', 'cebollas', 'cilantro', 'perejil', 'molondron', 'papa', 'papas', 'aguacate', 'remolacha', 'repollo', 'col', 'coliflor', 'tayota', 'tomate', 'tomates', 'yuca', 'lechuga', 'pepino', 'espinaca', 'brocoli', 'yautia', 'name'}) ||
      hasPrefix(const ['platan', 'zanahori']) ||
      c == 'vegetales' ||
      c == 'viveres') {
    return AssumedFoodCategory.vegetables;
  }

  // 12. Otros alimentos (fallback seguro)
  return AssumedFoodCategory.other;
}
