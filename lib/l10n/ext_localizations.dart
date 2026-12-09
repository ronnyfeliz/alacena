// GENERATED WRAPPER AROUND MODULAR 22-LOCALE TABLES.
import '../domain/models/appliance_models.dart';
import '../domain/models/smart_notification.dart';
import 'generated_ext/ext_cjk_th.dart';
import 'generated_ext/ext_el_ru_ar.dart';
import 'generated_ext/ext_es_en.dart';
import 'generated_ext/ext_romance_de.dart';
import 'generated_ext/ext_slavic_nordic.dart';

/// Extended 22-locale lookup tables for strings not stored in ARB files.
class ExtL10n {
  ExtL10n._(this.localeCode, this._table);

  final String localeCode;
  final Map<String, String> _table;

  static const Map<String, Map<String, String>> _tables = {
    'es': extStringsEs,
    'en': extStringsEn,
    'pt': extStringsPt,
    'fr': extStringsFr,
    'it': extStringsIt,
    'de': extStringsDe,
    'ro': extStringsRo,
    'pl': extStringsPl,
    'cs': extStringsCs,
    'sk': extStringsSk,
    'da': extStringsDa,
    'sv': extStringsSv,
    'nb': extStringsNb,
    'fi': extStringsFi,
    'el': extStringsEl,
    'ru': extStringsRu,
    'ar': extStringsAr,
    'ja': extStringsJa,
    'zh': extStringsZh,
    'zh_TW': extStringsZhTw,
    'ko': extStringsKo,
    'th': extStringsTh,
  };

  /// Normalizes any Flutter locale tag to one of the 22 supported keys.
  static String normalizeLocale(String locale) {
    final clean = locale.trim().replaceAll('-', '_');
    if (clean.isEmpty) return 'es';
    if (clean == 'zh_TW' ||
        clean.startsWith('zh_Hant') ||
        clean.endsWith('_TW') ||
        clean.endsWith('_HK') ||
        clean.endsWith('_MO')) {
      return 'zh_TW';
    }
    final base = clean.split('_').first.toLowerCase();
    if (base == 'no') return 'nb';
    if (_tables.containsKey(base)) return base;
    return 'es';
  }

  /// All 22 supported locale keys in [ExtL10n].
  static List<String> get supportedKeys => _tables.keys.toList(growable: false);

  /// Resolves [ExtL10n] for [locale] (falls back to `'es'` if unknown).
  factory ExtL10n.of(String locale) {
    final key = normalizeLocale(locale);
    return ExtL10n._(key, _tables[key] ?? extStringsEs);
  }

  /// Direct key lookup with English and Spanish safety fallbacks.
  String tr(String key, [Map<String, Object?> params = const {}]) {
    var value =
        _table[key] ?? extStringsEn[key] ?? extStringsEs[key] ?? key;
    if (params.isNotEmpty) {
      params.forEach((p, v) {
        value = value.replaceAll('{$p}', '${v ?? ''}');
      });
    }
    return value;
  }

  // --- Notification categories ---
  String smartNotificationCategory(SmartNotificationCategory cat) => switch (cat) {
    SmartNotificationCategory.expiration => tr('notifCatExpiration'),
    SmartNotificationCategory.outOfStock => tr('notifCatOutOfStock'),
    SmartNotificationCategory.lowStock => tr('notifCatLowStock'),
    SmartNotificationCategory.shoppingList => tr('notifCatShoppingList'),
    SmartNotificationCategory.habits => tr('notifCatHabits'),
    SmartNotificationCategory.personalized => tr('notifCatPersonalized'),
    SmartNotificationCategory.backups => tr('notifCatBackups'),
    SmartNotificationCategory.system => tr('notifCatSystem'),
  };

  // --- Meal labels ---
  String dishMealLabel(String meal, {String? fallbackCategory}) {
    switch (meal.trim().toLowerCase()) {
      case 'desayuno':
        return tr('mealDesayuno');
      case 'almuerzo':
      case 'comida':
        return tr('mealAlmuerzo');
      case 'cena':
        return tr('mealCena');
      case 'merienda':
        return tr('mealMerienda');
      case 'bebida':
        return tr('mealBebida');
      case 'postre':
        return tr('mealPostre');
      case 'bocadillo':
      case 'snack':
        return tr('mealBocadillo');
      case 'cualquier':
        return tr('mealCualquier');
      default:
        if (fallbackCategory != null && fallbackCategory.trim().isNotEmpty) {
          return dishCategoryLabel(fallbackCategory);
        }
        return meal;
    }
  }

  // --- Dish category labels (returns null if not a known dish category) ---
  String dishCategoryLabel(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'acompañantes' || 'acompanantes' => tr('dishCatAcompanantes'),
      'almuerzos' => tr('dishCatAlmuerzos'),
      'bebidas' => tr('dishCatBebidas'),
      'bocadillos' => tr('dishCatBocadillos'),
      'cenas' => tr('dishCatCenas'),
      'desayunos' => tr('dishCatDesayunos'),
      'ingredientes' => tr('dishCatIngredientes'),
      'pastas' => tr('dishCatPastas'),
      'postres' => tr('dishCatPostres'),
      'postres tradicionales dominicanos' => tr('dishCatPostresDom'),
      'rellenos' => tr('dishCatRellenos'),
      'sopas' => tr('dishCatSopas'),
      _ => raw,
    };
  }

  // --- Variant group labels ---
  String variantGroupLabel(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'carnes' => tr('vgCarnes'),
      'pescados y mariscos' => tr('vgPescadosMariscos'),
      'vegetarianos' => tr('vgVegetarianos'),
      'variantes mixtas' => tr('vgMixtas'),
      _ => raw,
    };
  }

  // --- Quick-add food catalog category / group labels ---
  String foodGroupLabel(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'frutas y vegetales' => tr('fgFrutasVegetales'),
      'frutas' => tr('fgFrutas'),
      'vegetales' => tr('fgVegetales'),
      'carnes' => tr('fgCarnes'),
      'pescados' || 'pescados y mariscos' => tr('fgPescadosMariscos'),
      'lacteos' || 'lácteos' => tr('fgLacteos'),
      'cereales y granos' || 'granos' => tr('fgCerealesGranos'),
      'legumbres' => tr('fgLegumbres'),
      'condimentos' => tr('fgCondimentos'),
      'especias' => tr('fgEspecias'),
      'condimentos y especias' => tr('fgCondimentosEspecias'),
      'bebidas' => tr('fgBebidas'),
      'snacks' => tr('fgSnacks'),
      'hogar' || 'limpieza' || 'hogar y cuidado personal' => tr('fgHogarLimpieza'),
      'panaderia y cereales' || 'panadería y cereales' => tr('fgPanaderiaCereales'),
      'otros' => tr('fgOtros'),
      _ => raw,
    };
  }

  // --- Cooking / pantry units ---
  String unitLabel(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    return switch (trimmed.toLowerCase()) {
      'unidad' || 'ud' || 'pc' => tr('uUnidad'),
      'unidades' || 'uds' || 'pcs' => tr('uUnidades'),
      'lb' => tr('uLb'),
      'libra' => tr('uLibra'),
      'libras' => tr('uLibras'),
      'kg' => tr('uKg'),
      'g' => tr('uG'),
      'oz' => tr('uOz'),
      'onza' => tr('uOnza'),
      'onzas' => tr('uOnzas'),
      'l' => tr('uL'),
      'litro' => tr('uLitro'),
      'litros' => tr('uLitros'),
      'ml' => tr('uMl'),
      'taza' || 'cup' => tr('uTaza'),
      'tazas' || 'cups' => tr('uTazas'),
      'cda' || 'tbsp' => tr('uCda'),
      'cdas' => tr('uCdas'),
      'cucharada' => tr('uCucharada'),
      'cucharadas' => tr('uCucharadas'),
      'cdta' || 'tsp' => tr('uCdta'),
      'cucharadita' => tr('uCucharadita'),
      'pizca' || 'pinch' => tr('uPizca'),
      'diente' || 'clove' => tr('uDiente'),
      'dientes' || 'cloves' => tr('uDientes'),
      'astilla' || 'stick' => tr('uAstilla'),
      'astillas' => tr('uAstillas'),
      'ramito' || 'sprig' => tr('uRamito'),
      'rebanada' || 'slice' => tr('uRebanada'),
      'rebanadas' || 'slices' => tr('uRebanadas'),
      'lonjas' => tr('uLonjas'),
      'lata' => tr('uLata'),
      'latas' => tr('uLatas'),
      'paquete' => tr('uPaquete'),
      'botella' => tr('uBotella'),
      'caja' => tr('uCaja'),
      'bolsa' => tr('uBolsa'),
      'frasco' => tr('uFrasco'),
      'sobre' => tr('uSobre'),
      'manojo' || 'bunch' => tr('uManojo'),
      'racimo' => tr('uRacimo'),
      'cabeza' => tr('uCabeza'),
      'docena' => tr('uDocena'),
      'galón' || 'galon' => tr('uGalon'),
      'piezas' => tr('uPiezas'),
      _ => trimmed,
    };
  }

  // --- Appliance fields ---
  String applianceField(String applianceId, String field, String fallback) {
    final key = 'app_${applianceId}_$field';
    return _table[key] ?? extStringsEn[key] ?? extStringsEs[key] ?? fallback;
  }

  String applianceTier(ApplianceTier tier) => switch (tier) {
    ApplianceTier.essential => tr('tierEssential'),
    ApplianceTier.useful => tr('tierUseful'),
    ApplianceTier.optional => tr('tierOptional'),
  };
}
