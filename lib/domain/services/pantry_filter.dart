import '../models.dart';

/// Expiration status buckets derived from [PantryItem.expiresAt].
enum PantryExpirationFilter { expired, expiringSoon, noExpiration }

/// Stock-level buckets derived from [PantryItem.quantity].
enum PantryQuantityFilter { available, low, outOfStock }

/// Immutable search and filter state for the Pantry screen.
class PantryFilterCriteria {
  const PantryFilterCriteria({
    this.query = '',
    this.categories = const {},
    this.expirationFilters = const {},
    this.quantityFilters = const {},
    this.locations = const {},
  });

  final String query;
  final Set<String> categories;
  final Set<PantryExpirationFilter> expirationFilters;
  final Set<PantryQuantityFilter> quantityFilters;
  final Set<String> locations;

  bool get hasQuery => query.trim().isNotEmpty;

  bool get hasFilters =>
      categories.isNotEmpty ||
      expirationFilters.isNotEmpty ||
      quantityFilters.isNotEmpty ||
      locations.isNotEmpty;

  bool get isActive => hasQuery || hasFilters;

  int get activeFilterCount =>
      categories.length +
      expirationFilters.length +
      quantityFilters.length +
      locations.length;

  PantryFilterCriteria copyWith({
    String? query,
    Set<String>? categories,
    Set<PantryExpirationFilter>? expirationFilters,
    Set<PantryQuantityFilter>? quantityFilters,
    Set<String>? locations,
  }) => PantryFilterCriteria(
    query: query ?? this.query,
    categories: categories ?? this.categories,
    expirationFilters: expirationFilters ?? this.expirationFilters,
    quantityFilters: quantityFilters ?? this.quantityFilters,
    locations: locations ?? this.locations,
  );

  /// Clears all active filter chips while keeping the current search query.
  PantryFilterCriteria clearFilters() => PantryFilterCriteria(query: query);

  /// Clears both the search query and all active filter chips.
  PantryFilterCriteria clearAll() => const PantryFilterCriteria();
}

const _diacriticMap = <String, String>{
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ä': 'a',
  'ã': 'a',
  'å': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ó': 'o',
  'ò': 'o',
  'ô': 'o',
  'ö': 'o',
  'õ': 'o',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ñ': 'n',
  'ç': 'c',
  'ý': 'y',
  'ÿ': 'y',
};

final _multiWhitespace = RegExp(r'\s+');

/// Normalizes text for case- and accent-insensitive pantry search.
String normalizePantrySearchText(String value) {
  if (value.isEmpty) return '';
  final buffer = StringBuffer();
  for (final codeUnit in value.toLowerCase().runes) {
    final char = String.fromCharCode(codeUnit);
    buffer.write(_diacriticMap[char] ?? char);
  }
  return buffer.toString().trim().replaceAll(_multiWhitespace, ' ');
}

/// Evaluates whether [item] matches all active search tokens and filters.
///
/// Multiple filter groups are combined with logical AND; multiple options
/// selected within the same group are combined with logical OR.
List<PantryItem> filterPantryItems({
  required List<PantryItem> items,
  required PantryFilterCriteria criteria,
  required String Function(String category) categoryLabelBuilder,
  DateTime? now,
}) {
  if (!criteria.isActive) return List<PantryItem>.of(items);

  final clock = now ?? DateTime.now();
  final today = DateTime(clock.year, clock.month, clock.day);
  final soonCutoff = today.add(const Duration(days: 7));
  final normalizedQuery = normalizePantrySearchText(criteria.query);
  final queryTokens = normalizedQuery.isEmpty
      ? const <String>[]
      : normalizedQuery.split(' ');

  return items.where((item) {
    if (queryTokens.isNotEmpty) {
      final haystack = normalizePantrySearchText([
        item.name,
        item.category,
        categoryLabelBuilder(item.category),
        if (item.location != null) item.location!,
        if (item.note != null) item.note!,
        if (item.unit != null) item.unit!,
      ].join(' '));
      for (final token in queryTokens) {
        if (!haystack.contains(token)) return false;
      }
    }

    if (criteria.categories.isNotEmpty &&
        !criteria.categories.contains(item.category.toLowerCase())) {
      return false;
    }

    if (criteria.expirationFilters.isNotEmpty &&
        !_matchesExpiration(
          item.expiresAt,
          criteria.expirationFilters,
          today,
          soonCutoff,
        )) {
      return false;
    }

    if (criteria.quantityFilters.isNotEmpty &&
        !_matchesQuantity(item.quantity, criteria.quantityFilters)) {
      return false;
    }

    if (criteria.locations.isNotEmpty) {
      final loc = item.location?.trim().toLowerCase();
      if (loc == null || !criteria.locations.contains(loc)) return false;
    }

    return true;
  }).toList();
}

bool _matchesExpiration(
  DateTime? expiresAt,
  Set<PantryExpirationFilter> filters,
  DateTime today,
  DateTime soonCutoff,
) {
  if (expiresAt == null) {
    return filters.contains(PantryExpirationFilter.noExpiration);
  }
  final day = DateTime(expiresAt.year, expiresAt.month, expiresAt.day);
  if (day.isBefore(today)) {
    return filters.contains(PantryExpirationFilter.expired);
  }
  if (!day.isAfter(soonCutoff)) {
    return filters.contains(PantryExpirationFilter.expiringSoon);
  }
  return false;
}

bool _matchesQuantity(double? quantity, Set<PantryQuantityFilter> filters) {
  if (quantity == null || quantity <= 0) {
    return filters.contains(PantryQuantityFilter.outOfStock);
  }
  if (quantity <= 1) {
    return filters.contains(PantryQuantityFilter.low);
  }
  return filters.contains(PantryQuantityFilter.available);
}
