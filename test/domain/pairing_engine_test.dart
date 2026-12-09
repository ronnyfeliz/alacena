import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/services/pairing_engine.dart';
import 'package:alacena/domain/services/suggestion_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const pairing = PairingEngine();
  const suggestion = SuggestionEngine();

  const limonada = Dish(
    id: 'drink-limonada',
    name: 'Limonada',
    meal: 'bebida',
    category: 'Bebidas',
    description: 'Bebida cítrica fría.',
    ingredients: [DishIngredient(name: 'limón')],
    steps: ['Mezclar limón y agua.'],
  );
  const cafe = Dish(
    id: 'drink-cafe',
    name: 'Café con leche',
    meal: 'bebida',
    category: 'Bebidas',
    description: 'Café caliente cremoso.',
    ingredients: [DishIngredient(name: 'café'), DishIngredient(name: 'leche')],
    steps: ['Preparar café con leche.'],
  );
  const teJengibre = Dish(
    id: 'drink-te',
    name: 'Té de jengibre',
    meal: 'bebida',
    category: 'Bebidas',
    description: 'Infusión herbal tibia.',
    ingredients: [DishIngredient(name: 'jengibre')],
    steps: ['Hervir jengibre.'],
  );
  const ponche = Dish(
    id: 'drink-ponche',
    name: 'Ponche crema navideño',
    meal: 'bebida',
    category: 'Bebidas',
    description: 'Ponche especiado festivo.',
    ingredients: [DishIngredient(name: 'canela'), DishIngredient(name: 'leche')],
    steps: ['Mezclar ingredientes.'],
  );

  const pescado = Dish(
    id: 'food-pescado',
    name: 'Pescado con coco',
    meal: 'almuerzo',
    category: 'Almuerzos',
    description: 'Pescado guisado en salsa de coco.',
    prepMinutes: 15,
    cookMinutes: 25,
    ingredients: [DishIngredient(name: 'pescado'), DishIngredient(name: 'coco')],
    steps: ['Guisar pescado.'],
  );
  const mangu = Dish(
    id: 'food-mangu',
    name: 'Mangú con huevo',
    meal: 'desayuno',
    category: 'Desayunos',
    description: 'Puré de plátano verde con huevos.',
    ingredients: [DishIngredient(name: 'plátano'), DishIngredient(name: 'huevo')],
    steps: ['Hervir y majar plátanos.'],
  );
  const sopa = Dish(
    id: 'food-sopa',
    name: 'Sopa de pollo',
    meal: 'cena',
    category: 'Sopas',
    description: 'Caldo ligero casero.',
    ingredients: [DishIngredient(name: 'pollo')],
    steps: ['Hervir pollo.'],
  );
  const bizcocho = Dish(
    id: 'food-bizcocho',
    name: 'Bizcocho dominicano',
    meal: 'postre',
    category: 'Postres',
    description: 'Bizcocho esponjoso tradicional.',
    ingredients: [DishIngredient(name: 'harina'), DishIngredient(name: 'vainilla')],
    steps: ['Hornear.'],
  );
  const relleno = Dish(
    id: 'component-relleno',
    name: 'Relleno de carne',
    meal: 'cualquier',
    category: 'Rellenos',
    description: 'Solo relleno base.',
    ingredients: [DishIngredient(name: 'carne')],
    steps: ['Sofreír.'],
  );

  final catalog = [
    limonada,
    cafe,
    teJengibre,
    ponche,
    pescado,
    mangu,
    sopa,
    bizcocho,
    relleno,
  ];

  test('classifies drinks into gastronomic profiles', () {
    expect(pairing.classifyDrink(limonada), DrinkProfile.citrusFresh);
    expect(pairing.classifyDrink(cafe), DrinkProfile.hotCoffeeChocolate);
    expect(pairing.classifyDrink(teJengibre), DrinkProfile.herbalTea);
    expect(pairing.classifyDrink(ponche), DrinkProfile.festiveLiqueur);
  });

  test('recommends complementary drinks for food dishes', () {
    final seafoodDrink = pairing.recommendDrinksForDish(
      pescado,
      catalog,
      normalize: suggestion.normalize,
      pantryNames: const [],
      aliases: const {},
    );
    expect(seafoodDrink, hasLength(1));
    expect(seafoodDrink.single.dish.id, limonada.id);
    expect(seafoodDrink.single.reason, PairingReason.citrusEnhancesSeafood);

    final breakfastDrink = pairing.recommendDrinksForDish(
      mangu,
      catalog,
      normalize: suggestion.normalize,
      pantryNames: const [],
      aliases: const {},
    );
    expect(breakfastDrink.single.dish.id, cafe.id);
    expect(
      breakfastDrink.single.reason,
      PairingReason.warmCoffeeChocolateWithBreakfast,
    );
  });

  test(
    'recommends complementary food dishes for drinks and excludes non-dish components',
    () {
      final forLimonada = pairing.recommendDishesForDrink(
        limonada,
        catalog,
        normalize: suggestion.normalize,
        pantryNames: const [],
        aliases: const {},
      );
      expect(forLimonada, isNotEmpty);
      expect(forLimonada.first.dish.id, pescado.id);
      expect(forLimonada.first.reason, PairingReason.citrusEnhancesSeafood);
      expect(forLimonada.any((r) => r.dish.id == relleno.id), isFalse);

      final forCafe = pairing.recommendDishesForDrink(
        cafe,
        catalog,
        normalize: suggestion.normalize,
        pantryNames: const [],
        aliases: const {},
      );
      expect(forCafe.first.dish.id, mangu.id);

      final forTe = pairing.recommendDishesForDrink(
        teJengibre,
        catalog,
        normalize: suggestion.normalize,
        pantryNames: const [],
        aliases: const {},
      );
      expect(forTe.first.dish.id, sopa.id);
      expect(forTe.first.reason, PairingReason.herbalTeaWithLightOrSoup);

      final forPonche = pairing.recommendDishesForDrink(
        ponche,
        catalog,
        normalize: suggestion.normalize,
        pantryNames: const [],
        aliases: const {},
      );
      expect(forPonche.first.dish.id, bizcocho.id);
      expect(
        forPonche.first.reason,
        PairingReason.festiveDrinkWithDessertOrRoast,
      );
    },
  );
}
