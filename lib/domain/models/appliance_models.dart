import 'package:flutter/material.dart';

import '../../l10n/ext_localizations.dart';

/// Priority level for "Completa Tu Cocina" equipment recommendations.
enum ApplianceTier { essential, useful, optional }

/// Catalog definition for a kitchen appliance or electric cooking tool.
class KitchenAppliance {
  const KitchenAppliance({
    required this.id,
    required this.nameEs,
    required this.nameEn,
    required this.categoryEs,
    required this.categoryEn,
    required this.descriptionEs,
    required this.descriptionEn,
    required this.utilityEs,
    required this.utilityEn,
    required this.preparationsEs,
    required this.preparationsEn,
    required this.benefitEs,
    required this.benefitEn,
    required this.tier,
    required this.icon,
    required this.accentColor,
    this.imageAsset,
  });

  final String id;
  final String nameEs;
  final String nameEn;
  final String categoryEs;
  final String categoryEn;
  final String descriptionEs;
  final String descriptionEn;
  final String utilityEs;
  final String utilityEn;
  final String preparationsEs;
  final String preparationsEn;
  final String benefitEs;
  final String benefitEn;
  final ApplianceTier tier;
  final IconData icon;
  final Color accentColor;
  final String? imageAsset;

  /// Bundled asset path for the real appliance photograph.
  String get photoAsset => imageAsset ?? 'assets/appliances/$id.jpg';

  String localizedName(String locale) =>
      ExtL10n.of(locale).applianceField(id, 'name', nameEn);

  String localizedCategory(String locale) =>
      ExtL10n.of(locale).applianceField(id, 'cat', categoryEn);

  String localizedDescription(String locale) =>
      ExtL10n.of(locale).applianceField(id, 'desc', descriptionEn);

  String localizedUtility(String locale) =>
      ExtL10n.of(locale).applianceField(id, 'util', utilityEn);

  String localizedPreparations(String locale) =>
      ExtL10n.of(locale).applianceField(id, 'prep', preparationsEn);

  String localizedBenefit(String locale) =>
      ExtL10n.of(locale).applianceField(id, 'ben', benefitEn);
}

/// Selectable ownership duration unit for an appliance's optional age field.
enum ApplianceAgeUnit { years, months }

/// A kitchen appliance registered in the user's personal inventory.
class UserAppliance {
  const UserAppliance({
    required this.applianceId,
    this.quantity = 1,
    this.brand,
    this.notes,
    this.addedAt,
    this.price,
    this.ageValue,
    this.ageUnit,
  });

  final String applianceId;
  final int quantity;
  final String? brand;
  final String? notes;
  final DateTime? addedAt;
  final double? price;
  final double? ageValue;
  final ApplianceAgeUnit? ageUnit;

  UserAppliance copyWith({
    int? quantity,
    String? brand,
    bool clearBrand = false,
    String? notes,
    bool clearNotes = false,
    DateTime? addedAt,
    double? price,
    bool clearPrice = false,
    double? ageValue,
    ApplianceAgeUnit? ageUnit,
    bool clearTime = false,
  }) => UserAppliance(
    applianceId: applianceId,
    quantity: quantity ?? this.quantity,
    brand: clearBrand ? null : (brand ?? this.brand),
    notes: clearNotes ? null : (notes ?? this.notes),
    addedAt: addedAt ?? this.addedAt,
    price: clearPrice ? null : (price ?? this.price),
    ageValue: clearTime ? null : (ageValue ?? this.ageValue),
    ageUnit: clearTime ? null : (ageUnit ?? this.ageUnit),
  );

  Map<String, Object?> toJson() => {
    'applianceId': applianceId,
    'quantity': quantity,
    if (brand != null && brand!.trim().isNotEmpty) 'brand': brand!.trim(),
    if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
    if (addedAt != null) 'addedAt': addedAt!.toIso8601String(),
    if (price != null && price!.isFinite && price! >= 0) 'price': price,
    if (ageValue != null && ageValue!.isFinite && ageValue! >= 0)
      'ageValue': ageValue,
    if (ageValue != null && ageUnit != null) 'ageUnit': ageUnit!.name,
  };

  factory UserAppliance.fromJson(Map<String, Object?> json) {
    final rawPrice = (json['price'] as num?)?.toDouble();
    final safePrice = rawPrice != null && rawPrice.isFinite && rawPrice >= 0
        ? rawPrice
        : null;
    final rawAge = (json['ageValue'] as num?)?.toDouble();
    final safeAge = rawAge != null && rawAge.isFinite && rawAge >= 0
        ? rawAge
        : null;
    final rawUnit = json['ageUnit'] as String?;
    final safeUnit = switch (rawUnit) {
      'years' => ApplianceAgeUnit.years,
      'months' => ApplianceAgeUnit.months,
      _ => null,
    };
    final rawBrand = (json['brand'] as String?)?.trim();
    return UserAppliance(
      applianceId: json['applianceId'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt().clamp(1, 99) ?? 1,
      brand: (rawBrand == null || rawBrand.isEmpty) ? null : rawBrand,
      notes: (json['notes'] as String?)?.trim(),
      addedAt: json['addedAt'] is String
          ? DateTime.tryParse(json['addedAt']! as String)
          : null,
      price: safePrice,
      ageValue: safeAge,
      ageUnit: safeAge == null ? null : safeUnit,
    );
  }
}

/// Complete curated catalog of kitchen appliances organized by category.
const List<KitchenAppliance> kKitchenAppliancesCatalog = [
  KitchenAppliance(
    id: 'blender',
    nameEs: 'Licuadora',
    nameEn: 'Blender',
    categoryEs: 'Licuado y Preparación',
    categoryEn: 'Blending & Prep',
    descriptionEs: 'Tritura frutas, vegetales y hielo en segundos.',
    descriptionEn: 'Blends fruits, vegetables, and ice in seconds.',
    utilityEs: 'Preparar bebidas, salsas, sofritos y cremas suaves.',
    utilityEn: 'Make drinks, sauces, sofritos, and smooth purees.',
    preparationsEs: 'Batidas, jugos naturales, morir soñando, cremas y sazones.',
    preparationsEn: 'Smoothies, fresh juices, morir soñando, soups, and sauces.',
    benefitEs: 'Desbloquea decenas de bebidas tropicales y salsas caseras al instante.',
    benefitEn: 'Unlocks dozens of tropical drinks and homemade sauces instantly.',
    tier: ApplianceTier.essential,
    icon: Icons.blender_outlined,
    accentColor: Color(0xFF2E7D32),
  ),
  KitchenAppliance(
    id: 'air_fryer',
    nameEs: 'Freidora de Aire (Air Fryer)',
    nameEn: 'Air Fryer',
    categoryEs: 'Cocción Rápida y Saludable',
    categoryEn: 'Quick & Healthy Cooking',
    descriptionEs: 'Cocina con aire caliente logrando textura crujiente con poco aceite.',
    descriptionEn: 'Cooks with hot air for crispy results using minimal oil.',
    utilityEs: 'Freír con aire, dorar y recalentar manteniendo textura crocante.',
    utilityEn: 'Air-fry, crisp, and reheat while keeping food crunchy.',
    preparationsEs: 'Tostones en freidora de aire, pollo crujiente, quipes y empanadas.',
    preparationsEn: 'Air-fried tostones, crispy chicken, quipes, and empanadas.',
    benefitEs: 'Reduce el uso de aceite y acelera preparaciones diarias sin encender el horno.',
    benefitEn: 'Cuts oil usage and speeds up everyday meals without heating the oven.',
    tier: ApplianceTier.useful,
    icon: Icons.air_outlined,
    accentColor: Color(0xFFD84315),
  ),
  KitchenAppliance(
    id: 'electric_oven',
    nameEs: 'Horno Eléctrico',
    nameEn: 'Electric Oven',
    categoryEs: 'Cocción Rápida y Saludable',
    categoryEn: 'Quick & Healthy Cooking',
    descriptionEs: 'Hornea, gratina y asa con control preciso de temperatura.',
    descriptionEn: 'Bakes, broils, and roasts with accurate temperature control.',
    utilityEs: 'Hornear pastelones, carnes, postres y panadería casera.',
    utilityEn: 'Bake casseroles, roasts, desserts, and homemade breads.',
    preparationsEs: 'Pastelón de plátano maduro, flanes, pudín de pan, bizcochos y quipes horneados.',
    preparationsEn: 'Sweet plantain pastelón, flans, bread pudding, cakes, and baked quipes.',
    benefitEs: 'Amplía enormemente tu repertorio de postres y platos gratinados.',
    benefitEn: 'Greatly expands your baked mains and traditional desserts.',
    tier: ApplianceTier.essential,
    icon: Icons.microwave_outlined,
    accentColor: Color(0xFF8D4E2A),
  ),
  KitchenAppliance(
    id: 'pressure_cooker',
    nameEs: 'Olla de Presión',
    nameEn: 'Pressure Cooker',
    categoryEs: 'Ollas y Cocción',
    categoryEn: 'Pots & Cookers',
    descriptionEs: 'Acelera la cocción de legumbres, carnes y caldos bajo presión.',
    descriptionEn: 'Speeds up cooking beans, meats, and stews under pressure.',
    utilityEs: 'Ablandar habichuelas, guandules y carnes en una fracción del tiempo.',
    utilityEn: 'Tenderize beans, pigeon peas, and meats in a fraction of the time.',
    preparationsEs: 'Habichuelas guisadas, sancocho, chivo guisado, res guisada y asopaos.',
    preparationsEn: 'Stewed beans, sancocho, stewed goat, beef stew, and asopao.',
    benefitEs: 'Ahorra hasta 70% del tiempo en guisos y legumbres tradicionales.',
    benefitEn: 'Saves up to 70% cooking time on traditional stews and legumes.',
    tier: ApplianceTier.essential,
    icon: Icons.soup_kitchen_outlined,
    accentColor: Color(0xFF5D4037),
  ),
  KitchenAppliance(
    id: 'rice_cooker',
    nameEs: 'Olla Arrocera',
    nameEn: 'Rice Cooker',
    categoryEs: 'Ollas y Cocción',
    categoryEn: 'Pots & Cookers',
    descriptionEs: 'Prepara arroz graneado automáticamente y lo mantiene caliente.',
    descriptionEn: 'Cooks fluffy rice automatically and keeps it warm.',
    utilityEs: 'Cocinar arroces diarios, moros y locrios sin supervisión constante.',
    utilityEn: 'Cook daily rice, moros, and locrios hands-free.',
    preparationsEs: 'Arroz blanco graneado, arroz con maíz, moro de guandules y locrios.',
    preparationsEn: 'White rice, rice with corn, moro de guandules, and locrios.',
    benefitEs: 'Garantiza arroz en su punto todos los días mientras preparas los acompañantes.',
    benefitEn: 'Delivers consistent rice every day while you prepare sides.',
    tier: ApplianceTier.useful,
    icon: Icons.rice_bowl_outlined,
    accentColor: Color(0xFF00695C),
  ),
  KitchenAppliance(
    id: 'microwave',
    nameEs: 'Microondas',
    nameEn: 'Microwave',
    categoryEs: 'Cocción Rápida y Saludable',
    categoryEn: 'Quick & Healthy Cooking',
    descriptionEs: 'Calienta, descongela y cocina preparaciones rápidas en minutos.',
    descriptionEn: 'Heats, defrosts, and cooks quick meals in minutes.',
    utilityEs: 'Calentar comidas, derretir mantequilla/chocolate y descongelar ingredientes.',
    utilityEn: 'Reheat meals, melt butter or chocolate, and defrost ingredients.',
    preparationsEs: 'Avena rápida, bebidas calientes, recalentar guisos y descongelar carnes.',
    preparationsEn: 'Quick oatmeal, hot drinks, reheating stews, and defrosting meats.',
    benefitEs: 'Ahorra tiempo en la rutina diaria y facilita aprovechar sobras.',
    benefitEn: 'Saves daily prep time and makes reheating leftovers effortless.',
    tier: ApplianceTier.essential,
    icon: Icons.kitchen_outlined,
    accentColor: Color(0xFF37474F),
  ),
  KitchenAppliance(
    id: 'mixer',
    nameEs: 'Batidora',
    nameEn: 'Mixer',
    categoryEs: 'Licuado y Preparación',
    categoryEn: 'Blending & Prep',
    descriptionEs: 'Bate, mezcla y monta cremas, masas y claras con facilidad.',
    descriptionEn: 'Whips, beats, and mixes batters, creams, and egg whites.',
    utilityEs: 'Preparar masas esponjosas, merengues y mezclas de repostería.',
    utilityEn: 'Prepare fluffy batters, meringues, and pastry mixtures.',
    preparationsEs: 'Bizcocho dominicano, tres leches, flanes, panqueques y tortillas.',
    preparationsEn: 'Dominican cake, tres leches, flans, pancakes, and omelets.',
    benefitEs: 'Logra texturas aireadas y homogéneas en postres y desayunos.',
    benefitEn: 'Achieves light, consistent textures in desserts and breakfasts.',
    tier: ApplianceTier.useful,
    icon: Icons.bakery_dining_outlined,
    accentColor: Color(0xFFAD1457),
  ),
  KitchenAppliance(
    id: 'coffee_maker',
    nameEs: 'Cafetera',
    nameEn: 'Coffee Maker',
    categoryEs: 'Desayuno y Bebidas',
    categoryEn: 'Breakfast & Drinks',
    descriptionEs: 'Prepara café aromático de forma rápida y uniforme.',
    descriptionEn: 'Brews aromatic coffee quickly and consistently.',
    utilityEs: 'Colar café fresco para desayunos, meriendas y postres con café.',
    utilityEn: 'Brew fresh coffee for breakfasts, snacks, and coffee desserts.',
    preparationsEs: 'Café dominicano, café con leche, flan de café y ponche de café.',
    preparationsEn: 'Dominican coffee, café con leche, coffee flan, and coffee punch.',
    benefitEs: 'Eleva los desayunos y aporta base de café fresco para postres.',
    benefitEn: 'Elevates morning routines and provides fresh coffee for desserts.',
    tier: ApplianceTier.useful,
    icon: Icons.coffee_maker_outlined,
    accentColor: Color(0xFF4E342E),
  ),
  KitchenAppliance(
    id: 'slow_cooker',
    nameEs: 'Olla de Cocción Lenta',
    nameEn: 'Slow Cooker',
    categoryEs: 'Ollas y Cocción',
    categoryEn: 'Pots & Cookers',
    descriptionEs: 'Cocina a baja temperatura durante horas concentrando los sabores.',
    descriptionEn: 'Simmers gently for hours to deepen flavors.',
    utilityEs: 'Preparar carnes desmenuzadas, sopas y guisos sin vigilancia.',
    utilityEn: 'Cook tender shredded meats, soups, and stews unattended.',
    preparationsEs: 'Carne ripiada, cerdo guisado, chivo guisado y sancochos suaves.',
    preparationsEn: 'Shredded beef, stewed pork, stewed goat, and rich stews.',
    benefitEs: 'Te permite dejar la comida cocinándose mientras realizas otras tareas.',
    benefitEn: 'Lets meals cook safely while you focus on other tasks.',
    tier: ApplianceTier.optional,
    icon: Icons.hot_tub_outlined,
    accentColor: Color(0xFF6A1B9A),
  ),
  KitchenAppliance(
    id: 'food_processor',
    nameEs: 'Procesador de Alimentos',
    nameEn: 'Food Processor',
    categoryEs: 'Licuado y Preparación',
    categoryEn: 'Blending & Prep',
    descriptionEs: 'Pica, ralla y tritura ingredientes sólidos en segundos.',
    descriptionEn: 'Chops, shreds, and grinds solid ingredients in seconds.',
    utilityEs: 'Rallar víveres, picar vegetales y preparar rellenos o masas.',
    utilityEn: 'Grate root vegetables, chop veggies, and mix fillings or doughs.',
    preparationsEs: 'Pasteles en hoja, arepitas de yuca, quipes, sofrito y ensaladas.',
    preparationsEn: 'Pasteles en hoja, cassava fritters, quipes, sofrito, and salads.',
    benefitEs: 'Reduce drásticamente el tiempo de picado y rallado manual.',
    benefitEn: 'Dramatically cuts manual chopping and grating prep time.',
    tier: ApplianceTier.useful,
    icon: Icons.settings_input_component_outlined,
    accentColor: Color(0xFF1565C0),
  ),
  KitchenAppliance(
    id: 'toaster',
    nameEs: 'Tostadora',
    nameEn: 'Toaster',
    categoryEs: 'Desayuno y Bebidas',
    categoryEn: 'Breakfast & Drinks',
    descriptionEs: 'Dora rebanadas de pan en minutos para desayunos y meriendas.',
    descriptionEn: 'Toasts bread slices in minutes for breakfasts and snacks.',
    utilityEs: 'Tostar pan de molde, pan integral y acompañantes de desayuno.',
    utilityEn: 'Toast sliced bread and breakfast sides quickly.',
    preparationsEs: 'Tostadas con aguacate, desayunos con huevo y meriendas rápidas.',
    preparationsEn: 'Avocado toast, egg breakfasts, and quick snacks.',
    benefitEs: 'Agiliza desayunos y meriendas sin ensuciar sartenes.',
    benefitEn: 'Speeds up breakfasts and snacks with zero pan cleanup.',
    tier: ApplianceTier.optional,
    icon: Icons.breakfast_dining_outlined,
    accentColor: Color(0xFFEF6C00),
  ),
  KitchenAppliance(
    id: 'sandwich_maker',
    nameEs: 'Sandwichera',
    nameEn: 'Sandwich Maker',
    categoryEs: 'Desayuno y Bebidas',
    categoryEn: 'Breakfast & Drinks',
    descriptionEs: 'Prensa y dora sándwiches calientes y rellenos crujientes.',
    descriptionEn: 'Presses and crisps hot stuffed sandwiches.',
    utilityEs: 'Preparar sándwiches calientes, queso derretido y cenas ligeras.',
    utilityEn: 'Make toasted sandwiches, melted cheese snacks, and light dinners.',
    preparationsEs: 'Sándwiches tostados, pan con queso y jamón, y meriendas calientes.',
    preparationsEn: 'Grilled sandwiches, ham and cheese melts, and warm snacks.',
    benefitEs: 'Resuelve cenas y meriendas calientes en menos de 5 minutos.',
    benefitEn: 'Creates warm snacks and light dinners in under 5 minutes.',
    tier: ApplianceTier.optional,
    icon: Icons.lunch_dining_outlined,
    accentColor: Color(0xFFC62828),
  ),
  KitchenAppliance(
    id: 'electric_grill',
    nameEs: 'Parrilla Eléctrica',
    nameEn: 'Electric Grill',
    categoryEs: 'Cocción Rápida y Saludable',
    categoryEn: 'Quick & Healthy Cooking',
    descriptionEs: 'Asa carnes, pescados y vegetales sin humo en interiores.',
    descriptionEn: 'Grills meats, fish, and vegetables indoors without smoke.',
    utilityEs: 'Cocinar a la plancha con marcas de parrilla y menos grasa.',
    utilityEn: 'Grill with sear marks and reduced fat.',
    preparationsEs: 'Pollo a la plancha, chimi dominicano, carnes asadas y vegetales.',
    preparationsEn: 'Grilled chicken, Dominican chimi, seared meats, and veggies.',
    benefitEs: 'Permite asar en casa de forma limpia, rápida y saludable.',
    benefitEn: 'Enables clean, quick indoor grilling year-round.',
    tier: ApplianceTier.optional,
    icon: Icons.outdoor_grill_outlined,
    accentColor: Color(0xFFBF360C),
  ),
  KitchenAppliance(
    id: 'waffle_maker',
    nameEs: 'Waflera',
    nameEn: 'Waffle Maker',
    categoryEs: 'Desayuno y Bebidas',
    categoryEn: 'Breakfast & Drinks',
    descriptionEs: 'Prepara wafles dorados y crujientes por fuera.',
    descriptionEn: 'Cooks golden, crispy waffles.',
    utilityEs: 'Hacer wafles dulces o salados de harina, avena o plátano.',
    utilityEn: 'Make sweet or savory waffles from flour, oats, or plantain.',
    preparationsEs: 'Wafles de desayuno, wafles de avena y versiones saladas de yuca.',
    preparationsEn: 'Breakfast waffles, oat waffles, and savory cassava waffles.',
    benefitEs: 'Añade variedad creativa a los desayunos de fin de semana.',
    benefitEn: 'Adds creative variety to weekend breakfasts.',
    tier: ApplianceTier.optional,
    icon: Icons.grid_view_outlined,
    accentColor: Color(0xFFF9A825),
  ),
  KitchenAppliance(
    id: 'dehydrator',
    nameEs: 'Deshidratador',
    nameEn: 'Food Dehydrator',
    categoryEs: 'Especializados',
    categoryEn: 'Specialty',
    descriptionEs: 'Deshidrata frutas, hierbas y snacks naturales conservando nutrientes.',
    descriptionEn: 'Dehydrates fruits, herbs, and natural snacks.',
    utilityEs: 'Conservar frutas de temporada y crear chips saludables o especias.',
    utilityEn: 'Preserve seasonal fruits and make healthy chips or dried herbs.',
    preparationsEs: 'Chips de plátano o guineo, frutas deshidratadas y hierbas secas.',
    preparationsEn: 'Plantain chips, dried fruits, and homemade dried herbs.',
    benefitEs: 'Ayuda a reducir el desperdicio de frutas y hierbas de tu despensa.',
    benefitEn: 'Helps reduce food waste from ripe fruits and fresh herbs.',
    tier: ApplianceTier.optional,
    icon: Icons.wb_sunny_outlined,
    accentColor: Color(0xFF00838F),
  ),
  KitchenAppliance(
    id: 'electric_kettle',
    nameEs: 'Hervidor Eléctrico',
    nameEn: 'Electric Kettle',
    categoryEs: 'Desayuno y Bebidas',
    categoryEn: 'Breakfast & Drinks',
    descriptionEs: 'Hierve agua en segundos para tés, infusiones y sopas.',
    descriptionEn: 'Boils water in seconds for teas, infusions, and soups.',
    utilityEs: 'Acelerar infusiones, avena caliente y agua para cocciones.',
    utilityEn: 'Speed up teas, hot oats, and boiling water for cooking.',
    preparationsEs: 'Té de jengibre, té de limoncillo, avena caliente y chocolate de agua.',
    preparationsEn: 'Ginger tea, lemongrass tea, hot oatmeal, and hot chocolate.',
    benefitEs: 'Reduce esperas al preparar bebidas calientes y caldos.',
    benefitEn: 'Cuts wait time for hot drinks and broths.',
    tier: ApplianceTier.optional,
    icon: Icons.emoji_food_beverage_outlined,
    accentColor: Color(0xFF0277BD),
  ),
  KitchenAppliance(
    id: 'freezer',
    nameEs: 'Freezer',
    nameEn: 'Freezer',
    categoryEs: 'Refrigeración',
    categoryEn: 'Refrigeration',
    descriptionEs: 'Congela carnes, víveres, helados y preparaciones por largo tiempo.',
    descriptionEn: 'Freezes meats, produce, ice cream, and meal prep for long-term storage.',
    utilityEs: 'Conservar ingredientes perecederos y enfriar postres congelados rápidamente.',
    utilityEn: 'Preserve perishable ingredients and chill frozen desserts fast.',
    preparationsEs: 'Paletas de frutas, helados caseros, cortes congelados y porciones listas.',
    preparationsEn: 'Fruit popsicles, homemade ice cream, frozen cuts, and prepped portions.',
    benefitEs: 'Prolonga la frescura de tus compras y evita desperdicios en la despensa.',
    benefitEn: 'Extends freshness of your groceries and minimizes pantry waste.',
    tier: ApplianceTier.useful,
    icon: Icons.ac_unit_rounded,
    accentColor: Color(0xFF0288D1),
  ),
  KitchenAppliance(
    id: 'water_dispenser',
    nameEs: 'Bebedero',
    nameEn: 'Water Dispenser',
    categoryEs: 'Electrodomésticos de agua',
    categoryEn: 'Water Appliances',
    descriptionEs: 'Suministra agua fría, natural o caliente purificada al instante.',
    descriptionEn: 'Dispenses chilled, ambient, or hot purified water on demand.',
    utilityEs: 'Servir agua fría para jugos, hielo y tés o infusiones rápidas.',
    utilityEn: 'Pour cold water for juices and iced drinks or hot water for infusions.',
    preparationsEs: 'Limonadas frías, jugos naturales, tizanas, tés e hidratación diaria.',
    preparationsEn: 'Chilled limeades, natural juices, infusions, teas, and daily hydration.',
    benefitEs: 'Agiliza la preparación de bebidas frías o calientes con agua lista todo el día.',
    benefitEn: 'Speeds up cold and hot drink preparation with purified water ready anytime.',
    tier: ApplianceTier.optional,
    icon: Icons.water_drop_outlined,
    accentColor: Color(0xFF00ACC1),
  ),
];

/// Fast lookup map of catalog appliances by [KitchenAppliance.id].
final Map<String, KitchenAppliance> kKitchenAppliancesById = {
  for (final item in kKitchenAppliancesCatalog) item.id: item,
};
