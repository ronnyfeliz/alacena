import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/services/pantry_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final referenceDate = DateTime(2026, 12, 7, 10);

  final sampleItems = <PantryItem>[
    PantryItem(
      id: '1',
      name: 'Leche Entera',
      category: 'lácteos',
      quantity: 3,
      unit: 'l',
      location: 'Nevera superior',
      expiresAt: DateTime(2026, 12, 10),
      note: 'Para el café',
    ),
    PantryItem(
      id: '2',
      name: 'Plátano Maduro',
      category: 'víveres',
      quantity: 1,
      unit: 'unidad',
      location: 'Canasta',
      expiresAt: DateTime(2026, 12, 5),
      note: 'Mangú del desayuno',
    ),
    const PantryItem(
      id: '3',
      name: 'Arroz Selecto',
      category: 'granos',
      quantity: 5,
      unit: 'kg',
      location: 'Alacena',
      note: 'Saco grande',
    ),
    PantryItem(
      id: '4',
      name: 'Azúcar Morena',
      category: 'otros',
      quantity: 0,
      unit: 'kg',
      location: 'Alacena',
      expiresAt: DateTime(2027, 6, 1),
    ),
  ];

  String labelFor(String category) => switch (category) {
    'lácteos' => 'Lácteos',
    'víveres' => 'Víveres',
    'granos' => 'Granos',
    'otros' => 'Otros',
    _ => category,
  };

  test('normalizePantrySearchText ignores case, accents, and extra spacing', () {
    expect(
      normalizePantrySearchText('  Plátano   MÁDURO  ñame  '),
      'platano maduro name',
    );
  });

  test(
    'global search matches name, category label, location, note, and multi-tokens',
    () {
      expect(
        filterPantryItems(
          items: sampleItems,
          criteria: const PantryFilterCriteria(query: 'lacteos'),
          categoryLabelBuilder: labelFor,
          now: referenceDate,
        ).map((e) => e.id),
        ['1'],
      );

      expect(
        filterPantryItems(
          items: sampleItems,
          criteria: const PantryFilterCriteria(query: 'mangu canasta'),
          categoryLabelBuilder: labelFor,
          now: referenceDate,
        ).map((e) => e.id),
        ['2'],
      );

      expect(
        filterPantryItems(
          items: sampleItems,
          criteria: const PantryFilterCriteria(query: 'azucar'),
          categoryLabelBuilder: labelFor,
          now: referenceDate,
        ).map((e) => e.id),
        ['4'],
      );
    },
  );

  test('filters by expiration buckets accurately around today and +7 days', () {
    expect(
      filterPantryItems(
        items: sampleItems,
        criteria: const PantryFilterCriteria(
          expirationFilters: {PantryExpirationFilter.expired},
        ),
        categoryLabelBuilder: labelFor,
        now: referenceDate,
      ).map((e) => e.id),
      ['2'],
    );

    expect(
      filterPantryItems(
        items: sampleItems,
        criteria: const PantryFilterCriteria(
          expirationFilters: {PantryExpirationFilter.expiringSoon},
        ),
        categoryLabelBuilder: labelFor,
        now: referenceDate,
      ).map((e) => e.id),
      ['1'],
    );

    expect(
      filterPantryItems(
        items: sampleItems,
        criteria: const PantryFilterCriteria(
          expirationFilters: {PantryExpirationFilter.noExpiration},
        ),
        categoryLabelBuilder: labelFor,
        now: referenceDate,
      ).map((e) => e.id),
      ['3'],
    );
  });

  test('filters by quantity buckets and supports multi-group combinations', () {
    expect(
      filterPantryItems(
        items: sampleItems,
        criteria: const PantryFilterCriteria(
          quantityFilters: {PantryQuantityFilter.available},
        ),
        categoryLabelBuilder: labelFor,
        now: referenceDate,
      ).map((e) => e.id),
      ['1', '3'],
    );

    expect(
      filterPantryItems(
        items: sampleItems,
        criteria: const PantryFilterCriteria(
          quantityFilters: {PantryQuantityFilter.low},
        ),
        categoryLabelBuilder: labelFor,
        now: referenceDate,
      ).map((e) => e.id),
      ['2'],
    );

    expect(
      filterPantryItems(
        items: sampleItems,
        criteria: const PantryFilterCriteria(
          quantityFilters: {PantryQuantityFilter.outOfStock},
        ),
        categoryLabelBuilder: labelFor,
        now: referenceDate,
      ).map((e) => e.id),
      ['4'],
    );

    // Combine query + category + location + quantity
    const combined = PantryFilterCriteria(
      query: 'saco',
      categories: {'granos'},
      quantityFilters: {PantryQuantityFilter.available},
      locations: {'alacena'},
    );
    expect(
      filterPantryItems(
        items: sampleItems,
        criteria: combined,
        categoryLabelBuilder: labelFor,
        now: referenceDate,
      ).map((e) => e.id),
      ['3'],
    );

    // clearFilters preserves query while removing filter selections
    final clearedFilters = combined.clearFilters();
    expect(clearedFilters.query, 'saco');
    expect(clearedFilters.hasFilters, isFalse);
  });

  test('filtering does not mutate the original list', () {
    final snapshot = List<PantryItem>.unmodifiable(sampleItems);
    final result = filterPantryItems(
      items: snapshot,
      criteria: const PantryFilterCriteria(categories: {'granos'}),
      categoryLabelBuilder: labelFor,
      now: referenceDate,
    );
    expect(result, hasLength(1));
    expect(snapshot, hasLength(4));
  });
}
