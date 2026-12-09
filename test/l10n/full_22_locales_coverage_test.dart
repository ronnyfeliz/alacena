import 'dart:convert';
import 'dart:io';

import 'package:alacena/data/database/app_database.dart';
import 'package:alacena/data/notifications/notification_preferences.dart';
import 'package:alacena/data/repositories/local_repositories.dart';
import 'package:alacena/domain/models.dart';
import 'package:alacena/domain/models/appliance_models.dart';
import 'package:alacena/domain/models/smart_notification.dart';
import 'package:alacena/domain/services/smart_notification_engine.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/l10n/ext_localizations.dart';
import 'package:alacena/l10n/locale_utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    sqfliteFfiInit();
  });

  test('AppLocalizations and ExtL10n cover all 22 locales without English/Spanish fallbacks', () {
    expect(supportedLanguageCodes, hasLength(22));
    expect(ExtL10n.supportedKeys, hasLength(22));
    expect(ExtL10n.normalizeLocale('zh-Hant-TW'), 'zh_TW');
    expect(ExtL10n.normalizeLocale('zh_TW'), 'zh_TW');
    expect(ExtL10n.normalizeLocale('no'), 'nb');

    final esArb = lookupAppLocalizations(localeFromCode('es'));
    final enArb = lookupAppLocalizations(localeFromCode('en'));
    final esExt = ExtL10n.of('es');
    final enExt = ExtL10n.of('en');

    for (final code in supportedLanguageCodes) {
      final l10n = lookupAppLocalizations(localeFromCode(code));
      expect(l10n.appName.trim(), isNotEmpty, reason: code);
      expect(l10n.dishes.trim(), isNotEmpty, reason: code);
      expect(l10n.recommendedDrinkTitle.trim(), isNotEmpty, reason: code);
      expect(l10n.recommendedDishTitle.trim(), isNotEmpty, reason: code);
      if (code != 'es' && code != 'en') {
        expect(
          l10n.recommendedDishTitle,
          isNot(enArb.recommendedDishTitle),
          reason: '$code ARB recommendedDishTitle fell back to EN',
        );
        expect(
          l10n.recommendedDishTitle,
          isNot(esArb.recommendedDishTitle),
          reason: '$code ARB recommendedDishTitle fell back to ES',
        );
      }

      final ext = ExtL10n.of(code);
      expect(ext.localeCode, code);
      for (final meal in ['desayuno', 'almuerzo', 'cena', 'postre', 'bebida']) {
        final label = ext.dishMealLabel(meal);
        expect(label.trim(), isNotEmpty, reason: '$code meal $meal');
        expect(label, isNot(contains('???')), reason: '$code meal $meal');
        if (code != 'es' && code != 'en' && meal == 'desayuno') {
          expect(label, isNot(enExt.dishMealLabel(meal)), reason: '$code meal $meal');
          expect(label, isNot(esExt.dishMealLabel(meal)), reason: '$code meal $meal');
        }
      }

      for (final cat in [
        'Desayunos',
        'Almuerzos',
        'Cenas',
        'Bocadillos',
        'Postres',
        'Postres Tradicionales Dominicanos',
        'Bebidas',
        'Sopas',
        'Pastas',
        'Rellenos',
        'Acompañantes',
        'Ingredientes',
      ]) {
        final label = ext.dishCategoryLabel(cat);
        expect(label.trim(), isNotEmpty, reason: '$code category $cat');
        expect(label, isNot(contains('???')), reason: '$code category $cat');
        if (code != 'es' && code != 'en' && (cat == 'Desayunos' || cat == 'Postres Tradicionales Dominicanos')) {
          expect(
            label,
            isNot(enExt.dishCategoryLabel(cat)),
            reason: '$code category $cat fell back to EN',
          );
          expect(
            label,
            isNot(esExt.dishCategoryLabel(cat)),
            reason: '$code category $cat fell back to ES',
          );
        }
      }

      for (final tier in ApplianceTier.values) {
        final label = ext.applianceTier(tier);
        expect(label.trim(), isNotEmpty, reason: '$code tier $tier');
        expect(label, isNot(contains('???')), reason: '$code tier $tier');
        if (code != 'es' && code != 'en' && tier == ApplianceTier.useful) {
          expect(label, isNot(enExt.applianceTier(tier)), reason: '$code tier $tier');
          expect(label, isNot(esExt.applianceTier(tier)), reason: '$code tier $tier');
        }
      }

      for (final cat in SmartNotificationCategory.values) {
        final label = ext.smartNotificationCategory(cat);
        expect(label.trim(), isNotEmpty, reason: '$code notif category $cat');
      }

      for (final appliance in kKitchenAppliancesCatalog) {
        expect(appliance.localizedName(code).trim(), isNotEmpty, reason: '$code ${appliance.id} name');
        expect(appliance.localizedCategory(code).trim(), isNotEmpty, reason: '$code ${appliance.id} cat');
        expect(appliance.localizedDescription(code).trim(), isNotEmpty, reason: '$code ${appliance.id} desc');
        if (code != 'es' && code != 'en') {
          expect(
            appliance.localizedDescription(code),
            isNot(appliance.descriptionEn),
            reason: '$code ${appliance.id} desc fell back to EN',
          );
          expect(
            appliance.localizedDescription(code),
            isNot(appliance.descriptionEs),
            reason: '$code ${appliance.id} desc fell back to ES',
          );
        }
      }
    }

    // Simplified vs Traditional Chinese must stay genuinely distinct.
    final zhExt = ExtL10n.of('zh');
    final twExt = ExtL10n.of('zh_TW');
    expect(zhExt.dishCategoryLabel('Postres'), isNot(twExt.dishCategoryLabel('Postres')));
  });

  test('all 326 dishes and 235 catalog foods support all 22 locales completely', () async {
    final rawDishes =
        jsonDecode(File('assets/data/dishes.json').readAsStringSync())
            as List<Object?>;
    expect(rawDishes, hasLength(326));
    final dishes = rawDishes
        .cast<Map<String, Object?>>()
        .map(Dish.fromJson)
        .toList(growable: false);

    final genericIds = <String>[];
    for (final dish in dishes) {
      if (const {
        'Pollo Guisado',
        'Carne de Res Guisada',
        'Ensalada de Aguacate',
        'Arroz con Leche',
      }.contains(dish.name)) {
        genericIds.add(dish.id);
      }
      for (final code in supportedLanguageCodes) {
        final name = dish.localizedName(code);
        final desc = dish.localizedDescription(code);
        final steps = dish.localizedSteps(code);
        expect(name, isNotEmpty, reason: '${dish.id} $code name');
        expect(name, isNot(contains('???')), reason: '${dish.id} $code name');
        expect(desc, isNotEmpty, reason: '${dish.id} $code desc');
        expect(desc, isNot(contains('???')), reason: '${dish.id} $code desc');
        expect(steps, isNotEmpty, reason: '${dish.id} $code steps');
        for (final step in steps) {
          expect(step.trim(), isNotEmpty, reason: '${dish.id} $code step');
          expect(step, isNot(contains('???')), reason: '${dish.id} $code step');
        }
        for (var i = 0; i < dish.ingredients.length; i++) {
          final ingName = dish.localizedIngredientName(i, code);
          expect(ingName, isNotEmpty, reason: '${dish.id} $code ing[$i]');
          expect(ingName, isNot(contains('???')), reason: '${dish.id} $code ing[$i]');
          final esUnit = dish.ingredients[i].unit;
          if (esUnit != null && esUnit.isNotEmpty) {
            final unit = dish.localizedIngredientUnit(i, code);
            expect(unit, isNotNull, reason: '${dish.id} $code unit[$i]');
            expect(unit!.trim(), isNotEmpty, reason: '${dish.id} $code unit[$i]');
            if (code == 'en') {
              expect(
                const {'cucharadas', 'cucharada', 'latas', 'astillas', 'rebanadas'}.contains(unit),
                isFalse,
                reason: '${dish.id} en residual Spanish unit $unit',
              );
            }
          }
        }
        final vg = dish.variantGroup(code);
        if (vg != null) {
          expect(vg.trim(), isNotEmpty, reason: '${dish.id} $code vgroup');
          expect(vg, isNot(contains('???')), reason: '${dish.id} $code vgroup');
        }
      }
    }

    for (final code in supportedLanguageCodes) {
      if (code != 'es' && code != 'en') {
        expect(
          ExtL10n.of(code).variantGroupLabel('Pescados y Mariscos'),
          isNot('Pescados y Mariscos'),
          reason: '$code vgroup',
        );
        expect(
          ExtL10n.of(code).variantGroupLabel('Pescados y Mariscos'),
          isNot(ExtL10n.of('en').variantGroupLabel('Pescados y Mariscos')),
          reason: '$code vgroup',
        );
      }
    }

    expect(genericIds, hasLength(4));
    for (final dish in dishes.where((d) => genericIds.contains(d.id))) {
      for (final code in supportedLanguageCodes.where((c) => c != 'es')) {
        expect(
          dish.localizedName(code),
          isNot(dish.localizedName('es')),
          reason: '${dish.name} ($code) should not stay in Spanish',
        );
      }
    }

    // Verify food_catalog_i18n.json and database seeding across all 22 locales.
    final catalogI18n =
        jsonDecode(File('assets/data/food_catalog_i18n.json').readAsStringSync())
            as Map<String, Object?>;
    expect(catalogI18n.length, 235);
    for (final entry in catalogI18n.entries) {
      final map = entry.value! as Map<String, Object?>;
      for (final code in supportedLanguageCodes.where((c) => c != 'es')) {
        final v = (map[code] as String?)?.trim() ?? '';
        expect(v, isNotEmpty, reason: 'food ${entry.key} missing $code');
        expect(v, isNot(contains('???')), reason: 'food ${entry.key} $code');
      }
    }

    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: AppDatabase.schemaVersion,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) => AppDatabase.createSchema(db),
      ),
    );
    addTearDown(db.close);
    final appDb = AppDatabase(testDatabase: db);
    await appDb.seedIfNeeded();
    final repo = LocalDishRepository(appDb);
    final catalog = await repo.getIngredientCatalog();

    final plantain = catalog.firstWhere((item) => item.name == 'Plátano Verde');
    final tuna = catalog.firstWhere((item) => item.name == 'Tuna (Atún)');
    final jalea = catalog.firstWhere((item) => item.name == 'Jalea');
    expect(plantain.displayName('ja'), 'Plátano Verde');
    expect(tuna.localizedName('zh'), isNot(tuna.localizedName('zh_TW')));
    expect(jalea.localizedName('zh'), isNot(jalea.localizedName('zh_TW')));

    for (final code in supportedLanguageCodes) {
      final locPlantain = plantain.localizedName(code);
      expect(locPlantain.trim(), isNotEmpty, reason: 'plantain $code');
      if (code != 'es') {
        expect(locPlantain, isNot(plantain.name), reason: 'plantain $code fell back to ES');
      }
      final locJalea = jalea.localizedName(code);
      expect(locJalea.trim(), isNotEmpty, reason: 'jalea $code');
      expect(locJalea, isNot(contains('???')), reason: 'jalea $code');
      if (code != 'es') {
        expect(locJalea, isNot(jalea.name), reason: 'jalea $code fell back to ES');
      }
    }
  });

  test('SmartNotificationEngine produces clean non-fallback alerts in all 22 locales', () {
    const engine = SmartNotificationEngine();
    final now = DateTime(2026, 12, 8, 9, 0);
    final pantry = [
      PantryItem(
        id: 'milk-1',
        name: 'Leche',
        quantity: 1,
        unit: 'l',
        expiresAt: now.add(const Duration(days: 1)),
      ),
    ];

    final esAlerts = engine.evaluate(
      pantryItems: pantry,
      shoppingItems: const [],
      purchaseHistory: const [],
      preferences: const NotificationPreferences(),
      now: now,
      locale: 'es',
    );
    expect(esAlerts, isNotEmpty);

    for (final code in supportedLanguageCodes) {
      final alerts = engine.evaluate(
        pantryItems: pantry,
        shoppingItems: const [],
        purchaseHistory: const [],
        preferences: const NotificationPreferences(),
        now: now,
        locale: code,
      );
      expect(alerts, isNotEmpty, reason: 'No alerts generated for $code');
      for (final alert in alerts) {
        expect(alert.title.trim(), isNotEmpty, reason: '$code alert title');
        expect(alert.message.trim(), isNotEmpty, reason: '$code alert message');
        expect(alert.message, contains('Leche'), reason: '$code alert product');
        expect(alert.message, isNot(contains('{')), reason: '$code unresolved placeholder');
        expect(alert.message, isNot(contains('???')), reason: '$code placeholder');
      }
      if (code != 'es') {
        expect(
          alerts.first.title,
          isNot(esAlerts.first.title),
          reason: '$code alert title stayed Spanish',
        );
      }
    }
  });

  test('New audit UI keys are translated in all 22 locales without EN/ES fallback', () {
    const keys = [
      'searchDishesHint',
      'cookpadDetail',
      'appliancesCredits',
      'devIdentityCredits',
      'techCredits',
      'statsHeroTitle',
      'guideStep7Title',
      'guideStep10Title',
      'myDishesFilter',
      'noMyDishesYet',
      'myDishBadge',
      'recipePendingBadge',
      'recipePendingHint',
      'recipeApproxMeasuresHint',
      'quickAddedToPantryToast',
      'quickAddedToShoppingToast',
      'deleteNotificationTitle',
      'notificationDeletedToast',
      'deleteAllNotificationsTitle',
      'deleteAllNotificationsConfirm',
      'confirmDeleteAllBtn',
      'allNotificationsDeletedToast',
      'legalHubSubtitle',
      'legalPoliciesGroup',
      'legalResourcesGroup',
      'creditOwnBadge',
      'creditMixedBadge',
      'licensesSearchHint',
      'openSourceRepoBtn',
      'versionSectionTitle',
      'versionBuildLabel',
      'faqSearchHint',
      'contactHeroSubtitle',
      'recurringSubtitle',
      'assumedActiveBadge',
      'movementsNewBatch',
      'movementsRestock',
      'movementsThisMonth',
      'homeQuickActions',
      'homeFeaturedDish',
      'deleteApplianceTitle',
      'deleteApplianceConfirm',
      'deleteItemConfirmBody',
      'missingAddedToShoppingToast',
      'aiAvailabilityBadge',
      'aiHeroSubtitle',
      'aiLocalProcessingTitle',
      'aiActiveCapabilitiesTitle',
      'aiStatusActive',
      'aiNoExternalLimitsTitle',
      'aiCapabilitySuggestionsTitle',
      'aiCapabilitySuggestionsDesc',
      'aiCapabilityAppliancesTitle',
      'aiCapabilityAppliancesDesc',
      'aiCapabilityAlertsTitle',
      'aiCapabilityAlertsDesc',
      'historyTodayFilter',
      'recipeBasicSectionTitle',
      'recipeTimingSectionTitle',
      'additionalInfoSection',
      'appliancePriceLabel',
      'applianceTimeLabel',
      'assumedCatBakery',
      'assumedCatDairy',
      'assumedCatOils',
      'assumedCatOther',
      'assumedCatVegetables',
      'assumedCategoryEmpty',
      'assumedCollapseAll',
      'assumedExpandAll',
      'invalidPriceError',
      'invalidTimeError',
      'myKitchenTabTitle',
      'applianceBrandOptionalHint',
      'notifAllowBtn',
      'notifOpenSettingsBtn',
      'notifPermDeniedDesc',
      'notifPermDeniedTitle',
      'notifPermDisabledOsDesc',
      'notifPermGrantedDesc',
      'notifPermGrantedTitle',
      'productOutOfStockMessage',
      'productOutOfStockTitle',
      'registerApplianceTitle',
      'searchAppliancesHint',
      'selectApplianceRequired',
      'soundClick',
      'soundPopup',
      'stockAlertsChannelDesc',
      'stockAlertsChannelName',
      'markAsRead',
      'notifUnreadLabel',
      'notificationReadLabel',
    ];
    final esExt = ExtL10n.of('es');
    final enExt = ExtL10n.of('en');
    for (final code in supportedLanguageCodes) {
      final ext = ExtL10n.of(code);
      for (final key in keys) {
        final value = ext.tr(key);
        expect(value.trim(), isNotEmpty, reason: '$code missing $key');
        expect(value, isNot(key), reason: '$code returned raw key $key');
        expect(value, isNot(contains('???')), reason: '$code $key ???');
        if (code != 'es' && code != 'en') {
          expect(value, isNot(esExt.tr(key)), reason: '$code $key fell back to ES');
          expect(value, isNot(enExt.tr(key)), reason: '$code $key fell back to EN');
        }
      }
      for (final sharedOkKey in const [
        'optionalFieldHint',
        'unitMonthSingular',
        'unitMonths',
        'unitYearSingular',
        'unitYears',
        'applianceBrandLabel',
      ]) {
        final value = ext.tr(sharedOkKey);
        expect(value.trim(), isNotEmpty, reason: '$code missing $sharedOkKey');
        expect(value, isNot(sharedOkKey), reason: '$code returned raw key $sharedOkKey');
        expect(value, isNot(contains('???')), reason: '$code $sharedOkKey ???');
      }
      // Verify placeholder keys substitute cleanly across all 22 locales
      final delConfirm = ext.tr('deleteNotificationConfirm', {'title': 'X'});
      expect(delConfirm, contains('X'));
      expect(delConfirm, isNot(contains('{')));
      final activeCount = ext.tr('assumedActiveCount', {'active': 3, 'total': 8});
      expect(activeCount, contains('3'));
      expect(activeCount, contains('8'));
      expect(activeCount, isNot(contains('{')));
      final expSoon = ext.tr('homeExpiringSoon', {'count': 2});
      expect(expSoon, contains('2'));
      expect(expSoon, isNot(contains('{')));
      final itemsCount = ext.tr('homeItemsCount', {'count': 12});
      expect(itemsCount, contains('12'));
      expect(itemsCount, isNot(contains('{')));
      final readyPct = ext.tr('homeReadyPercent', {'percent': 85});
      expect(readyPct, contains('85'));
      expect(readyPct, isNot(contains('{')));
      final movSum = ext.tr('movementsSummary', {'count': 4});
      expect(movSum, contains('4'));
      expect(movSum, isNot(contains('{')));
      final recLast = ext.tr('recurringLastPurchase', {'date': '08/12'});
      expect(recLast, contains('08/12'));
      expect(recLast, isNot(contains('{')));
      final recTot = ext.tr('recurringTotalProducts', {'count': 6});
      expect(recTot, contains('6'));
      expect(recTot, isNot(contains('{')));
      final histUnique = ext.tr('historyUniqueProducts', {'count': 5});
      expect(histUnique, contains('5'));
      expect(histUnique, isNot(contains('{')));
      final outOfStockMsg = ext.tr('productOutOfStockMessage', {'name': 'Leche'});
      expect(outOfStockMsg, contains('Leche'));
      expect(outOfStockMsg, isNot(contains('{')));
    }
    expect(
      ExtL10n.of('es').tr('productOutOfStockTitle'),
      'Producto agotado',
    );
    expect(
      ExtL10n.of('es').tr('productOutOfStockMessage', {'name': 'Arroz'}),
      'El producto "Arroz" ha sido marcado como agotado',
    );
    expect(
      ExtL10n.of('es').tr('quickAddedToPantryToast'),
      'Producto agregado correctamente a Despensa',
    );
    expect(
      ExtL10n.of('es').tr('quickAddedToShoppingToast'),
      'Producto agregado correctamente a Compras',
    );
    expect(
      ExtL10n.of('es').tr('missingAddedToShoppingToast'),
      'Faltantes agregados a mi lista',
    );
    expect(
      ExtL10n.of('es').tr('deleteApplianceTitle'),
      '¿Eliminar electrodoméstico?',
    );
    expect(
      ExtL10n.of('zh').tr('quickAddedToPantryToast'),
      isNot(ExtL10n.of('zh_TW').tr('quickAddedToPantryToast')),
    );
  });
}
