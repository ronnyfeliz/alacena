import 'dart:convert';
import 'dart:io';

import 'package:alacena/domain/models.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards the recipe data added for Dominican locrios and traditional sweets.
void main() {
  final dishes =
      (jsonDecode(File('assets/data/dishes.json').readAsStringSync())
              as List<Object?>)
          .cast<Map<String, Object?>>();

  Map<String, Object?>? byName(String name) {
    for (final dish in dishes) {
      final content = dish['content'] as Map<String, Object?>?;
      final spanish = content?['es'] as Map<String, Object?>?;
      if (spanish?['name'] == name) return dish;
    }
    return null;
  }

  Map<String, Object?> spanishOf(Map<String, Object?> dish) =>
      (dish['content']! as Map<String, Object?>)['es']!
          as Map<String, Object?>;

  test('Locrio Dominicano is the base recipe for grouped variations', () {
    final base = byName('Locrio Dominicano');
    expect(base, isNotNull);
    final baseId = base!['id'] as String;
    final baseEs = spanishOf(base);
    expect(baseEs['isBase'], isTrue);
    expect((baseEs['ingredients'] as List<Object?>), isNotEmpty);
    expect((baseEs['steps'] as List<Object?>), isNotEmpty);

    final allowedGroups = {
      'Carnes',
      'Pescados y Mariscos',
      'Vegetarianos',
      'Variantes Mixtas',
    };
    final variants = <String, String>{};
    for (final dish in dishes) {
      final es = spanishOf(dish);
      if (es['variantOf'] != baseId) continue;
      final name = es['name']! as String;
      variants[name] = es['variantGroup']! as String;
      expect(allowedGroups, contains(es['variantGroup']));
      expect(es['ingredients'] as List<Object?>, isNotEmpty, reason: name);
      expect(es['steps'] as List<Object?>, isNotEmpty, reason: name);
      final en =
          (dish['content']! as Map<String, Object?>)['en']!
              as Map<String, Object?>;
      expect(en['name'], isNotEmpty, reason: name);
      expect(en['ingredients'] as List<Object?>, hasLength(
        (es['ingredients'] as List<Object?>).length,
      ));
      expect(en['steps'] as List<Object?>, hasLength(
        (es['steps'] as List<Object?>).length,
      ));
    }

    expect(variants.keys, containsAll(<String>[
      'Locrio de Pollo',
      'Locrio de Salami',
      'Locrio de Longaniza',
      'Locrio de Arenque',
      'Locrio de Camarones',
      'Locrio de Pica Pica',
      'Locrio de Berenjena',
      'Locrio de Queso',
      'Locrio de Vegetales',
      'Locrio de Res',
      'Locrio de Bacalao',
      'Moro-Locrio de Chuleta',
      'Paella Locrio de Longaniza y Camarones',
    ]));
    expect(variants.values.toSet(), containsAll(allowedGroups));

    final retired = {'ec9b4fa3-58e1-5c77-bd19-30002d217a30',
      '64e51daf-62b4-5623-978c-8400f875d49e'};
    expect(
      dishes.map((dish) => dish['id']).where(retired.contains),
      isEmpty,
      reason: 'duplicate locrio stubs should stay retired',
    );
  });

  test('traditional sweets are complete and categorized', () {
    const names = [
      'Habas con Dulce',
      'Habichuelas con Dulce',
      'Chaca',
      'Trigo con Dulce',
      'Majarete',
      'Jalao',
      'Dulce de Batata',
      'Arroz con Leche',
      'Pudín de Pan',
    ];
    for (final name in names) {
      final dish = byName(name);
      expect(dish, isNotNull, reason: name);
      final es = spanishOf(dish!);
      expect(es['description'], isNotEmpty, reason: name);
      expect(es['ingredients'] as List<Object?>, isNotEmpty, reason: name);
      expect(es['steps'] as List<Object?>, isNotEmpty, reason: name);
      expect(dish['category'], 'Postres Tradicionales Dominicanos',
          reason: name);
      final image = dish['image'] as String?;
      expect(image, isNotNull, reason: name);
      expect(File(image!).existsSync(), isTrue, reason: name);
      expect(
        File(image).lengthSync(),
        greaterThan(1000),
        reason: '$name image should not be a placeholder',
      );
    }

    final habas = byName('Habas con Dulce')!;
    final habasEs = spanishOf(habas);
    expect(habas['meal'], 'postre');
    expect(habasEs['aliases'], containsAll(<String>[
      'Habas Dulces',
      'Habas con Dulce',
      'Sweet Fava Beans',
    ]));
    expect(habas['imageSource'], 'Recetas Nestlé');
  });

  test('all dishes have clean UTF-8, Title Case ES names, and EN translations', () {
    final junkPattern = RegExp(
      r'(glz\d+|clarag|sqcg|recipes|\d{3,}|_|--)',
      caseSensitive: false,
    );
    final mojibakePattern = RegExp(r'[ÃÂ\uFFFD]');
    final englishLeakPattern = RegExp(
      r'\b(milkshake|smoothie|juice|cake|pie|soup|stew|rice|chicken|beef|pork|fish|shrimp|beans|salad|bread|fried|roasted|baked|grilled|sweet|spicy|with|and|the|of|style|dominican|traditional|homemade|recipe|drink|dessert|breakfast|lunch|dinner|pudding|popsicle|popsicles|coconut|passion|pineapple|avocado|plantain|cassava|corn|cheese|egg|eggs)\b',
      caseSensitive: false,
    );
    const smallSpanishWords = {
      'de',
      'del',
      'la',
      'las',
      'el',
      'los',
      'con',
      'en',
      'y',
      'o',
      'a',
      'al',
      'sin',
      'por',
      'para',
    };

    for (final raw in dishes) {
      final id = raw['id'] as String;
      final content = raw['content']! as Map<String, Object?>;
      final es = content['es']! as Map<String, Object?>;
      final en = content['en']! as Map<String, Object?>;
      final esName = (es['name'] as String? ?? '').trim();
      final enName = (en['name'] as String? ?? '').trim();

      expect(esName, isNotEmpty, reason: 'Missing ES name for $id');
      expect(enName, isNotEmpty, reason: 'Missing EN name for $id');
      expect(junkPattern.hasMatch(esName), isFalse, reason: 'Junk in ES name: $esName');
      expect(junkPattern.hasMatch(enName), isFalse, reason: 'Junk in EN name: $enName');
      expect(mojibakePattern.hasMatch(esName), isFalse, reason: 'Mojibake in ES name: $esName');
      expect(mojibakePattern.hasMatch(enName), isFalse, reason: 'Mojibake in EN name: $enName');
      expect(
        englishLeakPattern.hasMatch(esName),
        isFalse,
        reason: 'English word leaked into ES name: $esName',
      );

      final words = esName.split(RegExp(r'\s+'));
      for (var i = 0; i < words.length; i++) {
        final clean = words[i].replaceAll(RegExp(r'[()¿¡?!,."]'), '');
        if (clean.isEmpty) continue;
        if (i == 0 || !smallSpanishWords.contains(clean.toLowerCase())) {
          expect(
            clean[0],
            clean[0].toUpperCase(),
            reason: 'Expected Title Case in "$esName" (word "$clean")',
          );
        }
      }

      final esIngredients = es['ingredients'] as List<Object?>;
      final esSteps = es['steps'] as List<Object?>;
      if (esIngredients.isNotEmpty) {
        final enIngredients = en['ingredients'] as List<Object?>;
        final enSteps = en['steps'] as List<Object?>;
        expect(
          (en['description'] as String? ?? '').trim(),
          isNotEmpty,
          reason: 'Missing EN description for complete recipe $esName',
        );
        expect(
          enIngredients,
          hasLength(esIngredients.length),
          reason: 'EN/ES ingredient count mismatch for $esName',
        );
        expect(
          enSteps,
          hasLength(esSteps.length),
          reason: 'EN/ES step count mismatch for $esName',
        );
      }
    }
  });

  test('Dish dynamically localizes names, descriptions, ingredients, units, and steps', () {
    final manguRaw = byName('Mangú')!;
    final mangu = Dish.fromJson(manguRaw);

    expect(mangu.localizedName('es'), 'Mangú');
    expect(mangu.localizedName('en'), 'Mangú');
    expect(mangu.localizedDescription('es'), contains('plátano'));
    expect(mangu.localizedDescription('en').toLowerCase(), contains('plantain'));
    expect(mangu.localizedIngredientName(0, 'es'), 'plátanos verdes');
    expect(mangu.localizedIngredientName(0, 'en'), 'green plantains');
    expect(mangu.localizedIngredientName(0, 'en_US'), 'green plantains');
    expect(mangu.localizedIngredientUnit(0, 'es'), 'uds');
    expect(mangu.localizedIngredientUnit(0, 'en'), 'pcs');
    expect(mangu.localizedSteps('es').first, contains('plátanos'));
    expect(mangu.localizedSteps('en').first, contains('plantains'));

    // Native French translation for Mangú ingredients & units.
    expect(mangu.localizedIngredientName(0, 'fr'), 'bananes plantains vertes');
    expect(mangu.localizedIngredientUnit(0, 'fr'), 'unités');
    // Fallback to Spanish for locales without dedicated dish content.
    expect(mangu.localizedIngredientName(0, 'xx'), 'plátanos verdes');
    expect(mangu.localizedIngredientUnit(0, 'xx'), 'uds');
  });
}
