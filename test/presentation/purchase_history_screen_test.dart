import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/repositories/repositories.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:alacena/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('purchase history confirms and invokes a safe reversal', (
    tester,
  ) async {
    final repository = _PurchaseHistoryRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          purchaseHistoryRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PurchaseHistoryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Arroz'), findsOneWidget);
    expect(find.text('Integral'), findsOneWidget);
    await tester.tap(find.byTooltip('Deshacer'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('¿Quieres deshacer esta compra'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Deshacer'));
    await tester.pumpAndSettle();

    expect(repository.reversedIds, ['purchase-1']);
    expect(
      find.text('Compra deshecha; el artículo volvió a tu lista.'),
      findsOneWidget,
    );
  });
}

class _PurchaseHistoryRepository implements PurchaseHistoryRepository {
  final List<String> reversedIds = [];
  final List<String> deletedIds = [];
  bool cleared = false;

  @override
  Future<List<PurchaseHistoryEntry>> getAll() async => [
    PurchaseHistoryEntry(
      id: 'purchase-1',
      product: 'Arroz',
      quantity: 1,
      unit: 'kg',
      category: 'granos',
      note: 'Integral',
      purchasedAt: DateTime(2026, 12, 1, 8),
      shoppingItemId: 'shopping-1',
      pantryItemId: 'pantry-1',
      pantryCreated: true,
      quantityAdded: 1,
      pantryUpdatedAt: '2026-12-01T08:00:00.000Z',
    ),
  ];

  @override
  Future<void> reversePurchase(String id) async => reversedIds.add(id);

  @override
  Future<void> delete(String id) async => deletedIds.add(id);

  @override
  Future<void> clearAll() async {
    cleared = true;
  }
}
