import '../l10n/ext_localizations.dart';

class PantryItem {
  const PantryItem({
    required this.id,
    required this.name,
    this.category = 'otros',
    this.quantity,
    this.unit,
    this.location,
    this.expiresAt,
    this.photoPath,
    this.note,
    this.ingredientId,
    this.isAssumed = false,
    this.imageAsset,
  });

  final String id;
  final String name;
  final String category;
  final double? quantity;
  final String? unit;
  final String? location;
  final DateTime? expiresAt;
  final String? photoPath;
  final String? note;
  final String? ingredientId;
  final bool isAssumed;
  final String? imageAsset;

  factory PantryItem.fromMap(Map<String, Object?> map) => PantryItem(
    id: map['id']! as String,
    name: map['name']! as String,
    category: map['category'] as String? ?? 'otros',
    quantity: (map['quantity'] as num?)?.toDouble(),
    unit: map['unit'] as String?,
    location: map['location'] as String?,
    expiresAt: map['expires_at'] == null
        ? null
        : DateTime.tryParse(map['expires_at']! as String),
    photoPath: map['photo_path'] as String?,
    note: map['note'] as String?,
    ingredientId: map['ingredient_id'] as String?,
    isAssumed: (map['is_assumed'] as int? ?? 0) == 1,
    imageAsset: map['image_asset'] as String?,
  );
}

class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.name,
    this.quantity,
    this.unit,
    this.photoPath,
    this.note,
    this.ingredientId,
    this.imageAsset,
    this.createdAt,
  });

  final String id;
  final String name;
  final double? quantity;
  final String? unit;
  final String? photoPath;
  final String? note;
  final String? ingredientId;
  final String? imageAsset;
  final DateTime? createdAt;

  factory ShoppingItem.fromMap(Map<String, Object?> map) => ShoppingItem(
    id: map['id']! as String,
    name: map['name']! as String,
    quantity: (map['quantity'] as num?)?.toDouble(),
    unit: map['unit'] as String?,
    photoPath: map['photo_path'] as String?,
    note: map['note'] as String?,
    ingredientId: map['ingredient_id'] as String?,
    imageAsset: map['image_asset'] as String?,
    createdAt: map['created_at'] is String
        ? DateTime.tryParse(map['created_at']! as String)
        : null,
  );
}

class PurchaseHistoryEntry {
  const PurchaseHistoryEntry({
    required this.id,
    required this.product,
    required this.quantity,
    required this.unit,
    required this.category,
    required this.purchasedAt,
    required this.shoppingItemId,
    required this.pantryItemId,
    required this.pantryCreated,
    required this.quantityAdded,
    required this.pantryUpdatedAt,
    this.presentation,
    this.note,
    this.priceCents,
    this.currency = 'DOP',
  });

  final String id;
  final String product;
  final double quantity;
  final String unit;
  final String? presentation;
  final String category;
  final String? note;
  final DateTime purchasedAt;
  final int? priceCents;
  final String currency;
  final String shoppingItemId;
  final String pantryItemId;
  final bool pantryCreated;
  final double quantityAdded;
  final String pantryUpdatedAt;

  factory PurchaseHistoryEntry.fromMap(Map<String, Object?> map) =>
      PurchaseHistoryEntry(
        id: map['id']! as String,
        product: map['product']! as String,
        quantity: (map['quantity']! as num).toDouble(),
        unit: map['unit']! as String,
        presentation: map['presentation'] as String?,
        category: map['category']! as String,
        note: map['note'] as String?,
        purchasedAt: DateTime.parse(map['purchased_at']! as String),
        priceCents: map['price_cents'] as int?,
        currency: map['currency']! as String,
        shoppingItemId: map['shopping_item_id']! as String,
        pantryItemId: map['pantry_item_id']! as String,
        pantryCreated: (map['pantry_created']! as int) == 1,
        quantityAdded: (map['quantity_added']! as num).toDouble(),
        pantryUpdatedAt: map['pantry_updated_at']! as String,
      );
}

class AssumedBasic {
  const AssumedBasic({
    required this.ingredientId,
    required this.name,
    required this.enabled,
    this.category = 'otros',
    this.imageAsset,
    this.translations = const {},
  });

  final String ingredientId;
  final String name;
  final bool enabled;
  final String category;
  final String? imageAsset;
  final Map<String, String> translations;

  /// Returns a localized display name while keeping the canonical [name] as fallback.
  String localizedName(String locale) =>
      _resolveLocalizedTranslation(translations, locale, name);
}

class BackupRetentionEvent {
  const BackupRetentionEvent({
    required this.id,
    required this.deletedAt,
    required this.retentionLimit,
  });

  final String id;
  final DateTime deletedAt;
  final int retentionLimit;

  factory BackupRetentionEvent.fromMap(Map<String, Object?> map) =>
      BackupRetentionEvent(
        id: map['id']! as String,
        deletedAt: DateTime.parse(map['affected_at']! as String),
        retentionLimit: map['retention_limit']! as int,
      );
}

class DishIngredient {
  const DishIngredient({
    required this.name,
    this.ingredientId,
    this.atTaste = false,
    this.amount,
    this.unit,
    this.baseAmount,
    this.baseUnit,
    this.optional = false,
    this.note,
  });

  final String name;
  final String? ingredientId;
  final bool atTaste;
  final double? amount;
  final String? unit;
  final double? baseAmount;
  final String? baseUnit;
  final bool optional;
  final String? note;

  factory DishIngredient.fromJson(Map<String, Object?> json) => DishIngredient(
    name: json['name']! as String,
    amount: (json['amount'] as num?)?.toDouble(),
    unit: json['unit'] as String?,
    optional: json['optional'] as bool? ?? false,
  );
}

class Dish {
  const Dish({
    required this.id,
    required this.name,
    required this.meal,
    required this.ingredients,
    required this.steps,
    this.source = 'seed',
    this.image,
    this.photoPath,
    this.description = '',
    this.mealTypes = const ['cualquier'],
    this.category,
    this.imageSource,
    this.imageUrl,
    this.servings,
    this.prepMinutes,
    this.cookMinutes,
    this.difficulty,
    this.note,
    this.isFavorite = false,
    this.content = const {},
  });

  final String id;
  final String name;
  final String meal;
  final List<DishIngredient> ingredients;
  final List<String> steps;
  final String source;
  final String? image;
  final String? photoPath;
  final String description;
  final List<String> mealTypes;
  final String? category;
  final String? imageSource;
  final String? imageUrl;
  final int? servings;
  final int? prepMinutes;
  final int? cookMinutes;
  final String? difficulty;
  final String? note;
  final bool isFavorite;
  final Map<String, Map<String, Object?>> content;

  bool get isUserRecipe => source == 'user';

  /// True when a catalog dish lacks complete ingredients or actionable steps.
  bool get isPendingCompletion =>
      ingredients.isEmpty ||
      steps.isEmpty ||
      steps.any((s) => s.toLowerCase().contains('consulta la preparación'));

  /// True when any required (non-optional, non-at-taste) ingredient has no numeric amount.
  bool get hasUnmeasuredIngredients => ingredients.any(
    (i) => !i.optional && !i.atTaste && (i.amount == null || i.amount! <= 0),
  );

  /// Identifier of the base recipe this dish is a variation of, when set.
  String? get parentDishId {
    final value = content['es']?['variantOf'];
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Whether this dish is the base recipe for a family of variations.
  bool get isBaseRecipe => content['es']?['isBase'] == true;

  /// Localized variant group (Carnes, Pescados y Mariscos, etc.).
  String? variantGroup(String locale) {
    final normalized = ExtL10n.normalizeLocale(locale);
    final localized =
        content[locale]?['variantGroup'] ?? content[normalized]?['variantGroup'];
    if (localized is String && localized.trim().isNotEmpty) {
      return localized.trim();
    }
    final spanish = content['es']?['variantGroup'];
    if (spanish is String && spanish.trim().isNotEmpty) {
      return ExtL10n.of(normalized).variantGroupLabel(spanish.trim());
    }
    return null;
  }

  /// Internal search aliases shipped with the catalog.
  List<String> aliases(String locale) {
    final normalized = ExtL10n.normalizeLocale(locale);
    final raw =
        content[locale]?['aliases'] ??
        content[normalized]?['aliases'] ??
        content['es']?['aliases'];
    if (raw is! List) return const [];
    return raw.whereType<String>().map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

  Map<String, Object?>? _contentForLocale(String locale) {
    final direct = content[locale];
    if (direct != null) return direct;
    final normalized = ExtL10n.normalizeLocale(locale);
    final normalizedContent = content[normalized];
    if (normalizedContent != null) return normalizedContent;
    final separatorIndex = locale.indexOf(RegExp(r'[-_]'));
    if (separatorIndex > 0) {
      return content[locale.substring(0, separatorIndex)];
    }
    return null;
  }

  String localizedName(String locale) {
    final localized = _contentForLocale(locale)?['name'];
    if (localized is String && localized.trim().isNotEmpty) {
      return localized.trim();
    }
    return name;
  }

  String localizedDescription(String locale) {
    final localized = _contentForLocale(locale)?['description'];
    if (localized is String && localized.trim().isNotEmpty) {
      return localized.trim();
    }
    return description;
  }

  String localizedIngredientName(int index, String locale) {
    if (index < 0 || index >= ingredients.length) return '';
    final localizedList = _contentForLocale(locale)?['ingredients'];
    if (localizedList is List && index < localizedList.length) {
      final entry = localizedList[index];
      if (entry is Map) {
        final localizedName = entry['name'];
        if (localizedName is String && localizedName.trim().isNotEmpty) {
          return localizedName.trim();
        }
      }
    }
    return ingredients[index].name;
  }

  String? localizedIngredientUnit(int index, String locale) {
    if (index < 0 || index >= ingredients.length) return null;
    final localizedList = _contentForLocale(locale)?['ingredients'];
    if (localizedList is List && index < localizedList.length) {
      final entry = localizedList[index];
      if (entry is Map) {
        final localizedUnit = entry['unit'];
        if (localizedUnit is String && localizedUnit.trim().isNotEmpty) {
          return localizedUnit.trim();
        }
      }
    }
    return ingredients[index].unit;
  }

  List<String> localizedSteps(String locale) {
    final localized = _contentForLocale(locale)?['steps'];
    if (localized is List && localized.isNotEmpty) {
      return localized.whereType<String>().toList();
    }
    return steps;
  }

  factory Dish.fromJson(Map<String, Object?> json) {
    final content =
        (json['content'] as Map<String, Object?>?) ??
        <String, Object?>{'es': json};
    final spanish = content['es']! as Map<String, Object?>;
    final meal = json['meal']! as String;
    final mealTypes = (json['mealTypes'] as List<Object?>?)?.cast<String>() ??
        [meal];
    return Dish(
      id: json['id']! as String,
      name: spanish['name']! as String,
      meal: meal,
      ingredients: (spanish['ingredients']! as List<Object?>)
          .map((item) => DishIngredient.fromJson(item! as Map<String, Object?>))
          .toList(),
      steps: (spanish['steps']! as List<Object?>).cast<String>(),
      image: json['image'] as String?,
      description: spanish['description'] as String? ?? '',
      mealTypes: mealTypes.isEmpty ? [meal] : mealTypes,
      category: json['category'] as String?,
      imageSource: json['imageSource'] as String?,
      imageUrl: json['imageUrl'] as String?,
      content: content.map(
        (key, value) => MapEntry(key, value! as Map<String, Object?>),
      ),
    );
  }
}

class CatalogIngredient {
  const CatalogIngredient({
    required this.id,
    required this.name,
    required this.category,
    required this.defaultUnit,
    required this.source,
    this.aliases = const [],
    this.translations = const {},
    this.imageAsset,
  });

  final String id;
  final String name;
  final String category;
  final String defaultUnit;
  final String source;
  final List<String> aliases;
  final Map<String, String> translations;
  final String? imageAsset;
  bool get isUserIngredient => source == 'user';

  String displayName(String locale) {
    // Food names are always displayed in Spanish; other locales are internal
    // search/import synonyms and must never be shown to the user.
    return name;
  }

  /// Returns the localized ingredient name for [locale], falling back to [name].
  String localizedName(String locale) {
    if (isUserIngredient) return name;
    return _resolveLocalizedTranslation(translations, locale, name);
  }
}

String _resolveLocalizedTranslation(
  Map<String, String> translations,
  String locale,
  String fallback,
) {
  final direct = translations[locale];
  if (direct != null && direct.trim().isNotEmpty) return direct.trim();
  final normalized = ExtL10n.normalizeLocale(locale);
  final normMatch = translations[normalized];
  if (normMatch != null && normMatch.trim().isNotEmpty) {
    return normMatch.trim();
  }
  final sep = locale.indexOf(RegExp(r'[-_]'));
  if (sep > 0) {
    final base = translations[locale.substring(0, sep)];
    if (base != null && base.trim().isNotEmpty) return base.trim();
  }
  return fallback;
}

class DishMatch {
  const DishMatch({
    required this.dish,
    required this.available,
    required this.missing,
    required this.percent,
  });

  final Dish dish;
  final Set<String> available;
  final Set<String> missing;
  final int percent;
}
