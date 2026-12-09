import '../models.dart';
import 'pantry_filter.dart';

/// Purchase status filter for the Shopping screen.
enum ShoppingStatusFilter { pending, bought }

/// Date recency filter for shopping list items or purchases.
enum ShoppingRecencyFilter { today, last7Days, older }

/// Immutable search and filter state for the Shopping screen.
class ShoppingFilterCriteria {
  const ShoppingFilterCriteria({
    this.query = '',
    this.status = ShoppingStatusFilter.pending,
    this.categories = const {},
    this.recency,
  });

  final String query;
  final ShoppingStatusFilter status;
  final Set<String> categories;
  final ShoppingRecencyFilter? recency;

  bool get hasQuery => query.trim().isNotEmpty;

  bool get hasFilters =>
      status != ShoppingStatusFilter.pending ||
      categories.isNotEmpty ||
      recency != null;

  bool get isActive => hasQuery || hasFilters;

  int get activeFilterCount =>
      (status != ShoppingStatusFilter.pending ? 1 : 0) +
      categories.length +
      (recency != null ? 1 : 0);

  ShoppingFilterCriteria copyWith({
    String? query,
    ShoppingStatusFilter? status,
    Set<String>? categories,
    ShoppingRecencyFilter? recency,
    bool clearRecency = false,
  }) => ShoppingFilterCriteria(
    query: query ?? this.query,
    status: status ?? this.status,
    categories: categories ?? this.categories,
    recency: clearRecency ? null : (recency ?? this.recency),
  );

  ShoppingFilterCriteria clearFilters() => ShoppingFilterCriteria(query: query);

  ShoppingFilterCriteria clearAll() => const ShoppingFilterCriteria();
}

/// Pure, stateless global search and filter engine for Shopping items and
/// purchase history entries, reusing accent-insensitive normalization from
/// [pantry_filter.dart].
class ShoppingFilter {
  const ShoppingFilter();

  /// Resolves a category key for a [ShoppingItem] using a catalog lookup map.
  String resolveCategory(
    ShoppingItem item,
    Map<String, String> categoryByNormalizedName,
  ) {
    final norm = normalizePantrySearchText(item.name);
    final direct = categoryByNormalizedName[norm];
    if (direct != null && direct.trim().isNotEmpty) return direct.trim();
    return 'otros';
  }

  /// Extracts sorted unique category keys from pending items and bought entries.
  List<String> extractCategories({
    required List<ShoppingItem> pendingItems,
    required List<PurchaseHistoryEntry> boughtEntries,
    Map<String, String> categoryByNormalizedName = const {},
  }) {
    final seen = <String>{};
    for (final item in pendingItems) {
      seen.add(resolveCategory(item, categoryByNormalizedName));
    }
    for (final entry in boughtEntries) {
      if (entry.category.trim().isNotEmpty) {
        seen.add(entry.category.trim());
      }
    }
    final list = seen.toList()
      ..sort(
        (a, b) => normalizePantrySearchText(
          a,
        ).compareTo(normalizePantrySearchText(b)),
      );
    return list;
  }

  /// Filters pending [ShoppingItem]s by query, category, and recency.
  List<ShoppingItem> applyPending(
    List<ShoppingItem> items,
    ShoppingFilterCriteria criteria, {
    Map<String, String> categoryByNormalizedName = const {},
    String Function(String category)? categoryLabelOf,
    DateTime? now,
  }) {
    if (criteria.status == ShoppingStatusFilter.bought) {
      return const [];
    }
    final reference = now ?? DateTime.now();
    final tokens = _queryTokens(criteria.query);
    final normalizedCats =
        criteria.categories.map(normalizePantrySearchText).toSet();

    return items.where((item) {
      final category = resolveCategory(item, categoryByNormalizedName);
      if (normalizedCats.isNotEmpty &&
          !normalizedCats.contains(normalizePantrySearchText(category))) {
        return false;
      }

      if (criteria.recency != null) {
        if (!_matchesRecency(item.createdAt, criteria.recency!, reference)) {
          return false;
        }
      }

      if (tokens.isNotEmpty) {
        final haystack = normalizePantrySearchText([
          item.name,
          category,
          if (categoryLabelOf != null) categoryLabelOf(category),
          if (item.unit != null) item.unit!,
          if (item.note != null) item.note!,
        ].join(' '));
        for (final token in tokens) {
          if (!haystack.contains(token)) return false;
        }
      }

      return true;
    }).toList();
  }

  /// Filters bought [PurchaseHistoryEntry] records by query, category, and date.
  List<PurchaseHistoryEntry> applyBought(
    List<PurchaseHistoryEntry> entries,
    ShoppingFilterCriteria criteria, {
    String Function(String category)? categoryLabelOf,
    DateTime? now,
  }) {
    if (criteria.status == ShoppingStatusFilter.pending) {
      return const [];
    }
    final reference = now ?? DateTime.now();
    final tokens = _queryTokens(criteria.query);
    final normalizedCats =
        criteria.categories.map(normalizePantrySearchText).toSet();

    return entries.where((entry) {
      if (normalizedCats.isNotEmpty &&
          !normalizedCats.contains(normalizePantrySearchText(entry.category))) {
        return false;
      }

      if (criteria.recency != null) {
        if (!_matchesRecency(entry.purchasedAt, criteria.recency!, reference)) {
          return false;
        }
      }

      if (tokens.isNotEmpty) {
        final haystack = normalizePantrySearchText([
          entry.product,
          entry.category,
          if (categoryLabelOf != null) categoryLabelOf(entry.category),
          entry.unit,
          if (entry.presentation != null) entry.presentation!,
          if (entry.note != null) entry.note!,
        ].join(' '));
        for (final token in tokens) {
          if (!haystack.contains(token)) return false;
        }
      }

      return true;
    }).toList();
  }

  bool _matchesRecency(
    DateTime? date,
    ShoppingRecencyFilter recency,
    DateTime reference,
  ) {
    if (date == null) return false;
    final today = DateTime(reference.year, reference.month, reference.day);
    final target = DateTime(date.year, date.month, date.day);
    final diffDays = today.difference(target).inDays;
    return switch (recency) {
      ShoppingRecencyFilter.today => diffDays <= 0,
      ShoppingRecencyFilter.last7Days => diffDays >= 0 && diffDays <= 7,
      ShoppingRecencyFilter.older => diffDays > 7,
    };
  }

  List<String> _queryTokens(String query) {
    final normalized = normalizePantrySearchText(query);
    if (normalized.isEmpty) return const [];
    return normalized.split(' ').where((t) => t.isNotEmpty).toList();
  }
}
