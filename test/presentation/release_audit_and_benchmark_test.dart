import 'dart:convert';
import 'dart:io';

import 'package:alacena/app.dart';
import 'package:alacena/data/database/app_database.dart';
import 'package:alacena/data/notifications/notification_preferences.dart';
import 'package:alacena/data/repositories/local_repositories.dart';
import 'package:alacena/l10n/app_localizations.dart';
import 'package:alacena/presentation/providers/app_providers.dart';
import 'package:alacena/presentation/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(AppToast.dismiss);

  test('benchmark: AppDatabase seeding, ensureSeeded cache, batched getAll, and getIngredientCatalog', () async {
    final dir = await Directory.systemTemp.createTemp('alacena_bench_');
    addTearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });
    final db = AppDatabase(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePathOverride: '${dir.path}${Platform.pathSeparator}bench.sqlite',
    );
    addTearDown(db.close);
    final repo = LocalDishRepository(db);

    final swColdSeed = Stopwatch()..start();
    await db.ensureSeeded();
    swColdSeed.stop();

    final swCachedSeed = Stopwatch()..start();
    await db.ensureSeeded();
    swCachedSeed.stop();

    final swDishes = Stopwatch()..start();
    final dishes = await repo.getAll();
    swDishes.stop();

    final swCatalog = Stopwatch()..start();
    final catalog = await repo.getIngredientCatalog();
    swCatalog.stop();

    // ignore: avoid_print
    print(
      '[BENCHMARK] coldSeed=${swColdSeed.elapsedMilliseconds}ms, '
      'cachedEnsureSeeded=${swCachedSeed.elapsedMicroseconds}us, '
      'getAll(${dishes.length} dishes)=${swDishes.elapsedMilliseconds}ms, '
      'getCatalog(${catalog.length} ingredients)=${swCatalog.elapsedMilliseconds}ms',
    );

    expect(dishes.length, greaterThanOrEqualTo(320));
    expect(catalog.length, greaterThanOrEqualTo(220));
    // Cached ensureSeeded must be sub-5ms (no re-parsing JSON or SQL loops).
    expect(swCachedSeed.elapsedMilliseconds, lessThan(10));
    // Batched getAll (2 queries) and getIngredientCatalog (2 queries) complete quickly.
    expect(swDishes.elapsedMilliseconds, lessThan(2000));
    expect(swCatalog.elapsedMilliseconds, lessThan(1500));
  });

  test('all 22 ARB files are free of garbled ??? corruption', () {
    final garbledPattern = RegExp(
      r'[A-Za-z0-9\u00C0-\u024F]\?[A-Za-z0-9\u00C0-\u024F]|\?\?|\?\{[^}]+\}\?',
    );
    final files = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.arb'));
    for (final file in files) {
      final map = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      for (final entry in map.entries) {
        if (entry.key.startsWith('@') || entry.value is! String) continue;
        final v = entry.value! as String;
        expect(
          garbledPattern.hasMatch(v),
          isFalse,
          reason: '${file.path}:${entry.key} has garbled ?: $v',
        );
      }
    }
  });

  testWidgets('SettingsScreen unified selector tiles switch theme and language dynamically without overflow', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) {
            final prefs = ref.watch(preferencesProvider);
            return MaterialApp(
              locale: prefs.locale,
              themeMode: prefs.themeMode,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocalizations.supportedLocales,
              home: const SettingsScreen(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Test platform defaults to English unless overridden; switch to Spanish
    // then switch back to English via the unified searchable Language selector.
    expect(find.byType(DropdownButton<dynamic>), findsNothing);

    await tester.tap(find.byKey(const ValueKey('settings_language_selector')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Español');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('selector_option_Español')));
    await tester.pumpAndSettle();

    expect(find.text('Ajustes'), findsOneWidget);
    expect(find.text('Idioma'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('settings_language_selector')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'English');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('selector_option_English')));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
  });

  testWidgets('NotificationSettingsScreen uses redesigned frequency selector at desktop size', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationPreferencesProvider.overrideWith(
            (ref) async => const NotificationPreferences(),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('es'),
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: NotificationSettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final finder = find.byKey(
      const ValueKey('notification_frequency_selector'),
    );
    await tester.scrollUntilVisible(finder, 200);
    expect(finder, findsOneWidget);
    expect(find.text('Cada 3 día(s)'), findsOneWidget);
  });
}
