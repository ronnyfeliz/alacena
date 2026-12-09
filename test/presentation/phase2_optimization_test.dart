import 'package:alacena/app.dart';
import 'package:alacena/core/theme/app_theme.dart';
import 'package:alacena/data/notifications/notification_preferences.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/models/open_source_dependencies.dart';
import 'package:alacena/domain/models/smart_notification.dart';
import 'package:alacena/domain/repositories/repositories.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/l10n/ext_localizations.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:alacena/presentation/providers/smart_notification_providers.dart';
import 'package:alacena/presentation/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestPantryRepo implements PantryRepository {
  _TestPantryRepo({List<PantryItem>? seed, this.throwOnSave = false})
    : items = List.of(seed ?? const []);

  final List<PantryItem> items;
  final bool throwOnSave;

  @override
  Future<List<PantryItem>> getAll() async => List.of(items);

  @override
  Future<void> save(PantryItem item) async {
    if (throwOnSave) throw StateError('save failed');
    items.removeWhere((e) => e.id == item.id);
    items.add(item);
  }

  @override
  Future<void> delete(String id) async =>
      items.removeWhere((e) => e.id == id);

  @override
  Future<void> restoreDeleted(String id) async {}
}

class _TestShoppingRepo implements ShoppingRepository {
  _TestShoppingRepo({List<ShoppingItem>? seed, this.throwOnAdd = false})
    : items = List.of(seed ?? const []);

  final List<ShoppingItem> items;
  final bool throwOnAdd;

  @override
  Future<List<ShoppingItem>> getAll() async => List.of(items);

  @override
  Future<void> add(ShoppingItem item) async {
    if (throwOnAdd) throw StateError('add failed');
    items.add(item);
  }

  @override
  Future<void> update(ShoppingItem item) async {}

  @override
  Future<void> delete(String id) async =>
      items.removeWhere((e) => e.id == id);

  @override
  Future<void> restoreDeleted(String id) async {}

  @override
  Future<String?> markBought(String id) async => null;
}

class _TestDishRepo implements DishRepository {
  _TestDishRepo({
    List<Dish>? dishes,
    List<AssumedBasic>? basics,
    List<CatalogIngredient>? catalog,
  }) : dishes = List.of(dishes ?? const []),
       basics = List.of(basics ?? const []),
       catalog = List.of(catalog ?? const []);

  final List<Dish> dishes;
  final List<AssumedBasic> basics;
  final List<CatalogIngredient> catalog;

  @override
  Future<List<Dish>> getAll() async => List.of(dishes);

  @override
  Future<Map<String, String>> getAliases() async => const {};

  @override
  Future<List<AssumedBasic>> getAssumedBasics() async => List.of(basics);

  @override
  Future<void> setAssumedBasic(String ingredientId, bool enabled) async {
    for (var i = 0; i < basics.length; i++) {
      if (basics[i].ingredientId == ingredientId) {
        basics[i] = AssumedBasic(
          ingredientId: basics[i].ingredientId,
          name: basics[i].name,
          enabled: enabled,
        );
      }
    }
  }

  @override
  Future<List<CatalogIngredient>> getIngredientCatalog() async =>
      List.of(catalog);

  @override
  Future<List<CatalogIngredient>> findIngredientMatches(String query) async =>
      const [];

  @override
  Future<List<CatalogIngredient>> findSimilarIngredients(String query) async =>
      const [];

  @override
  Future<CatalogIngredient> createUserIngredient({
    required String name,
    required String category,
    required String defaultUnit,
    List<String> aliases = const [],
  }) async => CatalogIngredient(
    id: 'ing-user-1',
    name: name,
    category: category,
    defaultUnit: defaultUnit,
    source: 'user',
  );

  @override
  Future<void> saveUserRecipe(Dish recipe) async {
    dishes.removeWhere((d) => d.id == recipe.id);
    dishes.add(recipe);
  }

  @override
  Future<void> deleteUserRecipe(String id) async =>
      dishes.removeWhere((d) => d.id == id);

  @override
  Future<void> restoreUserRecipe(String id) async {}

  @override
  Future<void> setDishFavorite(String id, bool isFavorite) async {}
}

Widget _appShell(
  Widget child, {
  List<dynamic> overrides = const [],
  Locale locale = const Locale('es'),
  ThemeMode themeMode = ThemeMode.light,
}) {
  return ProviderScope(
    key: UniqueKey(),
    overrides: overrides.cast(),
    child: MaterialApp(
      locale: locale,
      themeMode: themeMode,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AppToast.dismiss();
  });

  testWidgets(
    'QuickCatalogScreen switches instantly, filters with X clear, shows exact toasts, and zooms photos independently',
    (tester) async {
      final pantryRepo = _TestPantryRepo();
      final shoppingRepo = _TestShoppingRepo();
      const catalog = <CatalogIngredient>[
        CatalogIngredient(
          id: 'cat_platano',
          name: 'Plátano Maduro',
          category: 'víveres',
          defaultUnit: 'unidad',
          source: 'catalog',
          imageAsset: 'assets/branding/alacena_icon.png',
        ),
        CatalogIngredient(
          id: 'cat_arroz',
          name: 'Arroz Blanco',
          category: 'granos',
          defaultUnit: 'lb',
          source: 'catalog',
        ),
      ];
      final dishRepo = _TestDishRepo(catalog: catalog);

      await tester.pumpWidget(
        _appShell(
          const QuickCatalogScreen(initialTarget: QuickCatalogTarget.pantry),
          overrides: [
            pantryRepositoryProvider.overrideWithValue(pantryRepo),
            shoppingRepositoryProvider.overrideWithValue(shoppingRepo),
            dishRepositoryProvider.overrideWithValue(dishRepo),
            ingredientCatalogProvider.overrideWith((_) async => catalog),
            suggestionInputsProvider.overrideWith(
              (ref) async => SuggestionInputs(
                dishes: const [],
                pantryItems: await pantryRepo.getAll(),
                aliases: const {},
                assumedBasics: const [],
              ),
            ),
            shoppingItemsProvider.overrideWith(
              (ref) async => await shoppingRepo.getAll(),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Switch between Despensa and Compras and verify instant rebuild without stalls.
      await tester.tap(find.text('Compras').first);
      await tester.pumpAndSettle();
      expect(find.text('Arroz Blanco'), findsOneWidget);

      final sw = Stopwatch()..start();
      await tester.tap(find.text('Despensa').first);
      await tester.pump();
      sw.stop();
      expect(sw.elapsedMilliseconds, lessThan(250));
      await tester.pumpAndSettle();

      // Tap photo thumbnail -> opens zoomable viewer WITHOUT adding product.
      await tester.tap(find.bySemanticsLabel('Ver fotografía').first);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('image_viewer_backdrop')), findsOneWidget);
      expect(pantryRepo.items, isEmpty);

      // Dismiss zoom viewer.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('image_viewer_backdrop')), findsNothing);

      // Search & clear with X button.
      await tester.enterText(
        find.byKey(const ValueKey('quick_catalog_search_field')),
        'arroz',
      );
      await tester.pumpAndSettle();
      expect(find.text('Arroz Blanco'), findsOneWidget);
      expect(find.text('Plátano Maduro'), findsNothing);
      expect(
        find.byKey(const ValueKey('quick_catalog_clear_search')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('quick_catalog_clear_search')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Plátano Maduro'), findsOneWidget);
      expect(find.text('Arroz Blanco'), findsOneWidget);

      // Add item to Despensa -> verify exact Innovatech toast message.
      await tester.tap(find.text('Arroz Blanco'));
      await tester.pumpAndSettle();
      expect(
        find.text('Producto agregado correctamente a Despensa'),
        findsOneWidget,
      );
      expect(pantryRepo.items.length, 1);

      // Switch target to Compras and add -> verify exact Compras toast message.
      await tester.tap(find.text('Compras').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Plátano Maduro'));
      await tester.pumpAndSettle();
      expect(
        find.text('Producto agregado correctamente a Compras'),
        findsOneWidget,
      );
      expect(shoppingRepo.items.length, 1);
    },
  );

  testWidgets(
    'QuickCatalogScreen never shows success toast when repository save fails',
    (tester) async {
      final failingPantry = _TestPantryRepo(throwOnSave: true);
      const catalog = <CatalogIngredient>[
        CatalogIngredient(
          id: 'cat_arroz',
          name: 'Arroz Blanco',
          category: 'granos',
          defaultUnit: 'lb',
          source: 'catalog',
        ),
      ];
      await tester.pumpWidget(
        _appShell(
          const QuickCatalogScreen(initialTarget: QuickCatalogTarget.pantry),
          overrides: [
            pantryRepositoryProvider.overrideWithValue(failingPantry),
            shoppingRepositoryProvider.overrideWithValue(
              _TestShoppingRepo(throwOnAdd: true),
            ),
            dishRepositoryProvider.overrideWithValue(
              _TestDishRepo(catalog: catalog),
            ),
            ingredientCatalogProvider.overrideWith((_) async => catalog),
            suggestionInputsProvider.overrideWith(
              (_) async => const SuggestionInputs(
                dishes: [],
                pantryItems: [],
                aliases: {},
                assumedBasics: [],
              ),
            ),
            shoppingItemsProvider.overrideWith((_) async => const []),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Arroz Blanco'));
      await tester.pumpAndSettle();
      expect(
        find.text('Producto agregado correctamente a Despensa'),
        findsNothing,
      );

      await tester.tap(find.text('Compras').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Arroz Blanco'));
      await tester.pumpAndSettle();
      expect(
        find.text('Producto agregado correctamente a Compras'),
        findsNothing,
      );
    },
  );

  testWidgets(
    'DishesScreen My Dishes filter isolates user dishes and highlights incomplete recipes',
    (tester) async {
      const userDish = Dish(
        id: 'user-1',
        name: 'Sancocho Casero',
        description: 'Receta familiar completa.',
        meal: 'almuerzo',
        mealTypes: ['almuerzo'],
        source: 'user',
        ingredients: [
          DishIngredient(name: 'Yuca', amount: 2, unit: 'lb'),
        ],
        steps: ['Hervir viandas y carne hasta ablandar.'],
      );
      const pendingCatalogDish = Dish(
        id: 'cat-pending-1',
        name: 'Yaniqueque Clásico',
        description: 'Masa crujiente tradicional.',
        meal: 'desayuno',
        mealTypes: ['desayuno'],
        source: 'catalog',
        ingredients: [],
        steps: [
          'Consulta la preparación verificada de Yaniqueque Clásico según tu gusto o receta familiar.',
        ],
      );

      final dishRepo = _TestDishRepo(dishes: const [userDish, pendingCatalogDish]);

      await tester.pumpWidget(
        _appShell(
          const DishesScreen(),
          overrides: [
            dishRepositoryProvider.overrideWithValue(dishRepo),
            pantryRepositoryProvider.overrideWithValue(_TestPantryRepo()),
            dishesProvider.overrideWith((_) async => const [userDish, pendingCatalogDish]),
            pantryItemsProvider.overrideWith((_) async => const []),
            assumedBasicsProvider.overrideWith((_) async => const []),
            aliasesProvider.overrideWith((_) async => const {}),
            suggestionInputsProvider.overrideWith(
              (_) async => const SuggestionInputs(
                dishes: [userDish, pendingCatalogDish],
                pantryItems: [],
                aliases: {},
                assumedBasics: [],
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final extEs = ExtL10n.of('es');
      final verticalScroll = find.byType(Scrollable).first;
      // Incomplete dish badge visible in global search results regardless of time of day.
      await tester.enterText(
        find.byKey(const ValueKey('dishes_search_field')),
        'Yaniqueque',
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.textContaining(extEs.tr('recipePendingBadge')),
        200,
        scrollable: verticalScroll,
      );
      expect(
        find.textContaining(extEs.tr('recipePendingBadge')),
        findsWidgets,
      );

      // Clear search -> tap My Dishes filter switch -> shows ONLY user dish.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('dishes_search_clear')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('dishes_my_dishes_switch')));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Sancocho Casero'),
        200,
        scrollable: verticalScroll,
      );
      expect(find.text('Sancocho Casero'), findsOneWidget);
      expect(find.text(extEs.tr('myDishBadge')), findsWidgets);
      expect(find.text('Yaniqueque Clásico'), findsNothing);

      // Turn filter off -> search & open pending dish to inspect informative pending card.
      await tester.drag(find.byType(CustomScrollView), const Offset(0, 400));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('dishes_my_dishes_switch')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('dishes_search_field')),
        'Yaniqueque',
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Yaniqueque Clásico'),
        200,
        scrollable: verticalScroll,
      );
      await tester.tap(find.text('Yaniqueque Clásico'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text(extEs.tr('recipePendingHint')), findsOneWidget);
    },
  );

  testWidgets(
    'NotificationsScreen requires explicit confirmation before deleting single or all notifications',
    (tester) async {
      final now = DateTime.now();
      await tester.pumpWidget(
        _appShell(
          const NotificationsScreen(),
          overrides: [
            notificationPreferencesProvider.overrideWith(
              (ref) async => const NotificationPreferences(),
            ),
            pantryItemsProvider.overrideWith(
              (ref) async => [
                PantryItem(
                  id: 'p1',
                  name: 'Leche Fresca',
                  category: 'lácteos',
                  quantity: 1,
                  unit: 'l',
                  expiresAt: now.add(const Duration(days: 1)),
                ),
                PantryItem(
                  id: 'p2',
                  name: 'Queso Blanco',
                  category: 'lácteos',
                  quantity: 0,
                  unit: 'lb',
                ),
              ],
            ),
            shoppingItemsProvider.overrideWith((ref) async => const []),
            purchaseHistoryProvider.overrideWith((ref) async => const []),
            backupNotificationSnapshotProvider.overrideWith(
              (ref) async => const BackupNotificationSnapshot(
                lastSuccessAt: null,
                lastFailureAt: null,
                lastFailureReason: null,
                lastBackupType: null,
                lastBackupLocation: null,
                isOverdue: false,
                retentionEvents: [],
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final extEs = ExtL10n.of('es');
      Finder deleteIcons() => find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('notif_delete_'),
      );
      final initialCards = deleteIcons().evaluate().length;
      expect(initialCards, greaterThanOrEqualTo(2));

      // Cancel single deletion -> notification stays.
      await tester.tap(deleteIcons().first);
      await tester.pumpAndSettle();
      expect(find.text(extEs.tr('deleteNotificationTitle')), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(deleteIcons(), findsNWidgets(initialCards));

      // Confirm single deletion -> decreases count by 1.
      await tester.tap(deleteIcons().first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Eliminar').last);
      await tester.pumpAndSettle();
      expect(deleteIcons(), findsNWidgets(initialCards - 1));

      // Clear all requires confirmation -> cancel preserves, confirm deletes all.
      await tester.tap(
        find.byKey(const ValueKey('clear_all_notifications_btn')),
      );
      await tester.pumpAndSettle();
      expect(find.text(extEs.tr('deleteAllNotificationsTitle')), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(deleteIcons(), findsNWidgets(initialCards - 1));

      await tester.tap(
        find.byKey(const ValueKey('clear_all_notifications_btn')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(extEs.tr('confirmDeleteAllBtn')));
      await tester.pumpAndSettle();
      expect(deleteIcons(), findsNothing);
    },
  );

  testWidgets(
    'AboutInnovatech, Faq, Contact, Credits and OpenSourceLicenses screens render real data',
    (tester) async {
      final extEs = ExtL10n.of('es');

      // 1. AboutInnovatechScreen omits build info while preserving Innovatech identity.
      await tester.pumpWidget(_appShell(const AboutInnovatechScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Acerca de Innovatech'), findsOneWidget);
      expect(find.text('Quiénes somos'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(extEs.tr('developedByInnovatech')),
        300,
      );
      expect(find.text(extEs.tr('developedByInnovatech')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('about_version_grid_card')),
        findsNothing,
      );
      expect(find.text(extEs.tr('versionSectionTitle')), findsNothing);
      expect(find.text('#1'), findsNothing);
      expect(find.text('net.innovatech.alacena'), findsNothing);

      // 2. FaqScreen filters dynamically.
      await tester.pumpWidget(_appShell(const FaqScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('faq_search_field')),
        'Innovatech',
      );
      await tester.pumpAndSettle();
      expect(find.text(extEs.tr('faqInno1Q')), findsOneWidget);

      // 3. ContactSupportScreen renders genuine official channels.
      await tester.pumpWidget(_appShell(const ContactSupportScreen()));
      await tester.pumpAndSettle();
      expect(find.text('innovatech.1801@gmail.com'), findsOneWidget);
      expect(find.text('809-756-0288'), findsOneWidget);
      expect(find.text('https://innovatech1801.netlify.app/'), findsOneWidget);

      // 4. OpenSourceLicensesScreen lists all real dependencies from pubspec.
      expect(kOpenSourceDependencies.length, greaterThanOrEqualTo(20));
      await tester.pumpWidget(_appShell(const OpenSourceLicensesScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('licenses_search_field')),
        'flutter_riverpod',
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(Card),
          matching: find.text('flutter_riverpod'),
        ),
        findsOneWidget,
      );
      expect(find.text('package_info_plus'), findsNothing);
    },
  );

  testWidgets(
    'Management screens and redesigned HomeScreen render live data cleanly',
    (tester) async {
      final extEs = ExtL10n.of('es');
      final now = DateTime.now();
      final historyEntries = [
        PurchaseHistoryEntry(
          id: 'h1',
          product: 'Arroz Selecto',
          quantity: 5,
          unit: 'lb',
          category: 'granos',
          purchasedAt: now.subtract(const Duration(days: 1)),
          shoppingItemId: 's1',
          pantryItemId: 'p1',
          pantryCreated: true,
          quantityAdded: 5,
          pantryUpdatedAt: now.toIso8601String(),
        ),
        PurchaseHistoryEntry(
          id: 'h2',
          product: 'Arroz Selecto',
          quantity: 5,
          unit: 'lb',
          category: 'granos',
          purchasedAt: now.subtract(const Duration(days: 10)),
          shoppingItemId: 's2',
          pantryItemId: 'p1',
          pantryCreated: false,
          quantityAdded: 5,
          pantryUpdatedAt: now.toIso8601String(),
        ),
      ];
      final shoppingRepo = _TestShoppingRepo();
      final dishRepo = _TestDishRepo(
        basics: const [
          AssumedBasic(ingredientId: 'b1', name: 'Sal', enabled: true),
          AssumedBasic(ingredientId: 'b2', name: 'Aceite', enabled: false),
        ],
      );

      // 1. RecurringPurchasesScreen shows frequency & adds to shopping.
      await tester.pumpWidget(
        _appShell(
          const RecurringPurchasesScreen(),
          overrides: [
            shoppingRepositoryProvider.overrideWithValue(shoppingRepo),
            purchaseHistoryProvider.overrideWith((_) async => historyEntries),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Arroz Selecto'), findsOneWidget);
      await tester.tap(find.text(extEs.tr('addShort')));
      await tester.pumpAndSettle();
      expect(shoppingRepo.items.length, 1);
      expect(find.text(extEs.tr('quickAddedToShoppingToast')), findsOneWidget);
      AppToast.dismiss();

      // 2. PantryMovementsScreen renders New Batch & Restock tags.
      await tester.pumpWidget(
        _appShell(
          const PantryMovementsScreen(),
          overrides: [
            purchaseHistoryProvider.overrideWith((_) async => historyEntries),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(extEs.tr('movementsNewBatch')), findsOneWidget);
      expect(find.text(extEs.tr('movementsRestock')), findsOneWidget);

      // 3. AssumedBasicsScreen renders active counter & filters.
      await tester.pumpWidget(
        _appShell(
          const AssumedBasicsScreen(),
          overrides: [
            dishRepositoryProvider.overrideWithValue(dishRepo),
            assumedBasicsProvider.overrideWith((_) async => dishRepo.basics),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sal'), findsOneWidget);
      expect(find.text('Aceite'), findsOneWidget);
      await tester.tap(find.text(extEs.tr('assumedFilterActive')));
      await tester.pumpAndSettle();
      expect(find.text('Sal'), findsOneWidget);
      expect(find.text('Aceite'), findsNothing);

      // 4. HomeScreen shows live KPIs, featured dish card, and quick actions.
      const completeDish = Dish(
        id: 'd1',
        name: 'Mangú Dominicano',
        description: 'Clásico desayuno.',
        meal: 'desayuno',
        mealTypes: ['desayuno'],
        ingredients: [
          DishIngredient(name: 'Plátano Verde', amount: 4, unit: 'unidad'),
        ],
        steps: ['Hervir los plátanos y majar con mantequilla.'],
      );

      await tester.pumpWidget(
        _appShell(
          const HomeScreen(),
          overrides: [
            notificationPreferencesProvider.overrideWith(
              (ref) async => const NotificationPreferences(),
            ),
            pantryItemsProvider.overrideWith(
              (ref) async => [
                PantryItem(
                  id: 'p1',
                  name: 'Plátano Verde',
                  category: 'víveres',
                  quantity: 4,
                  unit: 'unidad',
                  expiresAt: now.add(const Duration(days: 2)),
                ),
              ],
            ),
            shoppingItemsProvider.overrideWith(
              (ref) async => const [ShoppingItem(id: 's1', name: 'Cebolla')],
            ),
            purchaseHistoryProvider.overrideWith((_) async => const []),
            suggestionInputsProvider.overrideWith(
              (_) async => SuggestionInputs(
                dishes: const [completeDish],
                pantryItems: [
                  PantryItem(
                    id: 'p1',
                    name: 'Plátano Verde',
                    category: 'víveres',
                    quantity: 4,
                    unit: 'unidad',
                  ),
                ],
                aliases: const {},
                assumedBasics: const [],
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('home_featured_dish_card')),
        findsOneWidget,
      );
      expect(find.text('Mangú Dominicano'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(extEs.tr('homeQuickActions')),
        300,
      );
      expect(find.text(extEs.tr('homeQuickActions')), findsOneWidget);
    },
  );
}
