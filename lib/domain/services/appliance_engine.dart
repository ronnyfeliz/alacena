import '../models.dart';
import '../models/appliance_models.dart';
import 'pantry_filter.dart';

/// Describes how a dish relates to a specific appliance.
class DishApplianceRequirement {
  const DishApplianceRequirement({
    required this.appliance,
    required this.isStrictlyRequired,
  });

  final KitchenAppliance appliance;

  /// True when the recipe specifically relies on this appliance (e.g. Air Fryer
  /// tostones), false when alternative stove/manual cooking methods exist.
  final bool isStrictlyRequired;
}

/// Evaluation of how compatible a [Dish] is with the user's owned appliances.
class DishApplianceCompatibility {
  const DishApplianceCompatibility({
    required this.requirements,
    required this.ownedMatches,
    required this.missingAppliances,
    required this.requiresMissingEquipment,
  });

  final List<DishApplianceRequirement> requirements;
  final List<KitchenAppliance> ownedMatches;
  final List<KitchenAppliance> missingAppliances;

  /// True only if the recipe strictly depends on an appliance the user lacks.
  final bool requiresMissingEquipment;

  bool get hasAnyRequirement => requirements.isNotEmpty;

  /// True if the recipe can be prepared easily with owned equipment (or needs
  /// no special electric appliance at all).
  bool get isEasyWithOwnedEquipment =>
      !requiresMissingEquipment &&
      (requirements.isEmpty || ownedMatches.isNotEmpty);

  /// Score boost/penalty used to prioritize dishes that leverage multiple
  /// owned appliances while avoiding recommending equipment-blocked dishes.
  int get recommendationDelta {
    if (requiresMissingEquipment) return -40;
    if (ownedMatches.isEmpty) return 0;
    return 10 + (ownedMatches.length - 1) * 6;
  }
}

/// Recommendation item displayed in "Completa Tu Cocina".
class MissingApplianceRecommendation {
  const MissingApplianceRecommendation({
    required this.appliance,
    required this.compatibleDishCount,
  });

  final KitchenAppliance appliance;
  final int compatibleDishCount;
}

/// Pure domain service connecting kitchen appliances with recipes and
/// "Completa Tu Cocina" recommendations.
class ApplianceEngine {
  const ApplianceEngine();

  /// Identifies which kitchen appliances a [Dish] uses or benefits from.
  List<DishApplianceRequirement> detectRequirements(Dish dish) {
    final text = normalizePantrySearchText([
      dish.name,
      dish.description,
      dish.meal,
      dish.category ?? '',
      ...dish.steps,
    ].join(' '));

    final result = <DishApplianceRequirement>[];
    final added = <String>{};

    void add(String id, {bool strict = false}) {
      if (!added.add(id)) return;
      final appliance = kKitchenAppliancesById[id];
      if (appliance != null) {
        result.add(
          DishApplianceRequirement(
            appliance: appliance,
            isStrictlyRequired: strict,
          ),
        );
      }
    }

    // Air Fryer
    if (text.contains('freidora de aire') || text.contains('air fryer')) {
      add('air_fryer', strict: true);
    } else if (text.contains('tostones') ||
        text.contains('quipes') ||
        text.contains('empanada') ||
        text.contains('pastelitos') ||
        text.contains('yaroa')) {
      add('air_fryer', strict: false);
    }

    // Blender
    if (text.contains('licua') ||
        text.contains('batida') ||
        text.contains('batido') ||
        text.contains('jugo de ') ||
        text.contains('morir sonando') ||
        text.contains('smoothie') ||
        text.contains('crema de ')) {
      add(
        'blender',
        strict: text.contains('batida') || text.contains('batido'),
      );
    }

    // Electric Oven
    if (text.contains('hornea') ||
        text.contains('al horno') ||
        text.contains('horno') ||
        text.contains('pastelon') ||
        text.contains('flan') ||
        text.contains('pudin') ||
        text.contains('bizcocho') ||
        text.contains('tres leches') ||
        text.contains('arepa dominicana') ||
        text.contains('albondigon')) {
      add(
        'electric_oven',
        strict: text.contains('hornead') || text.contains('bizcocho'),
      );
    }

    // Pressure Cooker
    if (text.contains('olla de presion') ||
        text.contains('habichuelas') ||
        text.contains('guandules') ||
        text.contains('sancocho') ||
        text.contains('chivo guisado') ||
        text.contains('res guisada') ||
        text.contains('asopao') ||
        text.contains('mondongo') ||
        text.contains('rabo encendido')) {
      add('pressure_cooker', strict: false);
    }

    // Rice Cooker
    if (text.contains('arroz') ||
        text.contains('moro') ||
        text.contains('locrio') ||
        text.contains('chofan')) {
      add('rice_cooker', strict: false);
    }

    // Mixer
    if (text.contains('batidora') ||
        text.contains('bizcocho') ||
        text.contains('tres leches') ||
        text.contains('merengue') ||
        text.contains('ponche crema')) {
      add('mixer', strict: false);
    }

    // Coffee Maker
    if (text.contains('cafe dominicano') ||
        text.contains('cafe con leche') ||
        text.contains('flan de cafe') ||
        text.contains('ponche de cafe')) {
      add('coffee_maker', strict: false);
    }

    // Electric Grill
    if (text.contains('a la plancha') ||
        text.contains('parrilla') ||
        text.contains('chimi') ||
        text.contains('asado')) {
      add('electric_grill', strict: false);
    }

    // Food Processor
    if (text.contains('pasteles en hoja') ||
        text.contains('arepitas de yuca') ||
        text.contains('quipes') ||
        text.contains('sofrito')) {
      add('food_processor', strict: false);
    }

    // Slow Cooker
    if (text.contains('carne ripiada') ||
        text.contains('cerdo guisado') ||
        text.contains('chivo guisado') ||
        text.contains('sancocho')) {
      add('slow_cooker', strict: false);
    }

    // Electric Kettle
    if (text.contains('te de ') ||
        text.contains('avena caliente') ||
        text.contains('chocolate de agua')) {
      add('electric_kettle', strict: false);
    }

    // Freezer
    if (text.contains('helado') ||
        text.contains('paleta') ||
        text.contains('congel') ||
        text.contains('freezer') ||
        text.contains('tarta helada')) {
      add('freezer', strict: false);
    }

    // Water Dispenser
    if (text.contains('limonada') ||
        text.contains('tizana') ||
        text.contains('jugo de ') ||
        text.contains('agua fria') ||
        text.contains('bebedero')) {
      add('water_dispenser', strict: false);
    }

    return result;
  }

  /// Evaluates a [dish] against the user's [ownedApplianceIds].
  DishApplianceCompatibility evaluateDish(
    Dish dish,
    Set<String> ownedApplianceIds,
  ) {
    final reqs = detectRequirements(dish);
    final owned = <KitchenAppliance>[];
    final missing = <KitchenAppliance>[];
    var requiresMissing = false;

    for (final req in reqs) {
      if (ownedApplianceIds.contains(req.appliance.id)) {
        owned.add(req.appliance);
      } else {
        missing.add(req.appliance);
        if (req.isStrictlyRequired) {
          requiresMissing = true;
        }
      }
    }

    return DishApplianceCompatibility(
      requirements: reqs,
      ownedMatches: owned,
      missingAppliances: missing,
      requiresMissingEquipment: requiresMissing,
    );
  }

  /// Recommends dishes that best leverage the user's owned appliances while
  /// never prioritizing recipes that strictly require missing equipment.
  List<DishMatch> recommendForOwnedAppliances(
    List<DishMatch> rankedMatches,
    Set<String> ownedApplianceIds, {
    int limit = 10,
  }) {
    if (ownedApplianceIds.isEmpty) return const [];
    final eligible = <({DishMatch match, int score})>[];
    for (final match in rankedMatches) {
      final eval = evaluateDish(match.dish, ownedApplianceIds);
      if (eval.requiresMissingEquipment || eval.ownedMatches.isEmpty) continue;
      final score = match.percent + eval.recommendationDelta;
      eligible.add((match: match, score: score));
    }
    eligible.sort((a, b) {
      final s = b.score.compareTo(a.score);
      if (s != 0) return s;
      return b.match.percent.compareTo(a.match.percent);
    });
    return eligible.take(limit).map((e) => e.match).toList();
  }

  /// Builds "Completa Tu Cocina" recommendations for appliances not yet owned,
  /// prioritized by tier (essential -> useful -> optional) and recipe count.
  List<MissingApplianceRecommendation> buildCompleteYourKitchen(
    List<Dish> dishes,
    Set<String> ownedApplianceIds,
  ) {
    final counts = <String, int>{};
    for (final dish in dishes) {
      for (final req in detectRequirements(dish)) {
        counts[req.appliance.id] = (counts[req.appliance.id] ?? 0) + 1;
      }
    }

    final recommendations = <MissingApplianceRecommendation>[];
    for (final appliance in kKitchenAppliancesCatalog) {
      if (ownedApplianceIds.contains(appliance.id)) continue;
      recommendations.add(
        MissingApplianceRecommendation(
          appliance: appliance,
          compatibleDishCount: counts[appliance.id] ?? 0,
        ),
      );
    }

    recommendations.sort((a, b) {
      final tierDiff = a.appliance.tier.index.compareTo(b.appliance.tier.index);
      if (tierDiff != 0) return tierDiff;
      final countDiff = b.compatibleDishCount.compareTo(a.compatibleDishCount);
      if (countDiff != 0) return countDiff;
      return a.appliance.nameEs.compareTo(b.appliance.nameEs);
    });

    return recommendations;
  }
}
