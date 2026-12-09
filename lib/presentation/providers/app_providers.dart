import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/database/app_database.dart';
import '../../data/audio/sound_effects.dart';
import '../../data/repositories/local_repositories.dart';
import '../../data/notifications/notification_preferences.dart';
import '../../domain/models.dart';
import '../../domain/repositories/repositories.dart';
import '../../domain/services/pairing_engine.dart';
import '../../domain/services/suggestion_engine.dart';
import '../../l10n/locale_utils.dart';

class PreferencesState {
  const PreferencesState({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('es'),
  });
  final ThemeMode themeMode;
  final Locale locale;

  PreferencesState copyWith({ThemeMode? themeMode, Locale? locale}) =>
      PreferencesState(
        themeMode: themeMode ?? this.themeMode,
        locale: locale ?? this.locale,
      );
}

class SuggestionInputs {
  const SuggestionInputs({
    required this.dishes,
    required this.pantryItems,
    required this.aliases,
    required this.assumedBasics,
  });

  final List<Dish> dishes;
  final List<PantryItem> pantryItems;
  final Map<String, String> aliases;
  final List<AssumedBasic> assumedBasics;
}

class PreferencesNotifier extends Notifier<PreferencesState> {
  static const _themeKey = 'theme_mode';
  static const _localeKey = 'locale';

  @override
  PreferencesState build() {
    _restore();
    return const PreferencesState();
  }

  Future<void> _restore() async {
    final preferences = await SharedPreferences.getInstance();
    final systemLocale = WidgetsBinding.instance.platformDispatcher.locale;
    final storedLanguage = preferences.getString(_localeKey);
    final language = preferredLanguageCode(
      storedCode: storedLanguage,
      systemLocale: systemLocale,
    );
    final theme = ThemeMode.values.firstWhere(
      (mode) => mode.name == preferences.getString(_themeKey),
      orElse: () => ThemeMode.system,
    );
    state = PreferencesState(
      themeMode: theme,
      locale: localeFromCode(language),
    );
  }

  Future<void> setTheme(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themeKey, mode.name);
  }

  Future<void> setLocale(Locale locale) async {
    final code = locale.toString();
    if (!supportedLanguageCodes.contains(code)) {
      throw ArgumentError.value(code, 'locale', 'Unsupported language');
    }
    state = state.copyWith(locale: localeFromCode(code));
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_localeKey, code);
  }
}

final preferencesProvider =
    NotifierProvider<PreferencesNotifier, PreferencesState>(
      PreferencesNotifier.new,
    );

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

final soundEffectsProvider = Provider<SoundEffects>((ref) {
  final soundEffects = SoundEffects();
  ref.onDispose(soundEffects.dispose);
  return soundEffects;
});

/// Plays an audio effect safely from a [BuildContext] when a [ProviderScope]
/// is present in the widget tree, no-oping safely in isolated widget tests.
void playContextSound(BuildContext context, AlacenaSound sound) {
  try {
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(soundEffectsProvider).play(sound).catchError((_) {});
  } catch (_) {}
}

/// Export handler signature for Purchase History JSON/TXT exports.
typedef PurchaseHistoryExporter = Future<bool> Function({
  required String fileName,
  required String content,
  required String mimeType,
  required String dialogTitle,
  required String shareSubject,
});

/// Default production exporter writing verified bytes through [FilePicker] or
/// verified temporary storage + [SharePlus].
Future<bool> defaultPurchaseHistoryExporter({
  required String fileName,
  required String content,
  required String mimeType,
  required String dialogTitle,
  required String shareSubject,
}) async {
  final bytes = Uint8List.fromList(utf8.encode(content));
  if (bytes.isEmpty) {
    throw StateError('Generated export content is empty');
  }
  Uri? savedUri;
  var pickerSupported = true;
  try {
    final resultUri = await FilePicker.saveFile(
      dialogTitle: dialogTitle,
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
    );
    if (resultUri != null && resultUri.toString().trim().isNotEmpty) {
      savedUri = resultUri;
    }
  } catch (_) {
    pickerSupported = false;
    savedUri = null;
  }
  if (savedUri != null) {
    return true;
  }
  if (pickerSupported) {
    // Picker opened normally and user cancelled / dismissed without picking a path.
    return false;
  }

  final directory = await getTemporaryDirectory();
  final file = File('${directory.path}${Platform.pathSeparator}$fileName');
  await file.writeAsBytes(bytes, flush: true);
  if (!await file.exists() || await file.length() == 0) {
    throw StateError('Exported file verification failed');
  }
  final result = await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: mimeType)],
      subject: shareSubject,
    ),
  );
  return result.status != ShareResultStatus.dismissed;
}

final purchaseHistoryExporterProvider = Provider<PurchaseHistoryExporter>(
  (_) => defaultPurchaseHistoryExporter,
);

final notificationPreferencesProvider = FutureProvider<NotificationPreferences>(
  (ref) => NotificationPreferences.load(),
);

final pantryRepositoryProvider = Provider<PantryRepository>(
  (ref) => LocalPantryRepository(ref.watch(appDatabaseProvider)),
);
final shoppingRepositoryProvider = Provider<ShoppingRepository>(
  (ref) => LocalShoppingRepository(ref.watch(appDatabaseProvider)),
);
final purchaseHistoryRepositoryProvider = Provider<PurchaseHistoryRepository>(
  (ref) => LocalPurchaseHistoryRepository(ref.watch(appDatabaseProvider)),
);
final dishRepositoryProvider = Provider<DishRepository>(
  (ref) => LocalDishRepository(ref.watch(appDatabaseProvider)),
);
final suggestionEngineProvider = Provider((ref) => const SuggestionEngine());
final pairingEngineProvider = Provider((ref) => const PairingEngine());

// TODO: Include notes in future pantry, shopping, and purchase-history searches.
final pantryItemsProvider = FutureProvider<List<PantryItem>>(
  (ref) => ref.watch(pantryRepositoryProvider).getAll(),
);
final shoppingItemsProvider = FutureProvider<List<ShoppingItem>>(
  (ref) => ref.watch(shoppingRepositoryProvider).getAll(),
);
final purchaseHistoryProvider = FutureProvider<List<PurchaseHistoryEntry>>(
  (ref) => ref.watch(purchaseHistoryRepositoryProvider).getAll(),
);
final backupRetentionEventsProvider =
    FutureProvider<List<BackupRetentionEvent>>(
      (ref) => ref.watch(appDatabaseProvider).withDatabase((db) async {
        final rows = await db.query(
          'notification_events',
          where: 'deleted_at IS NULL AND event_type = ?',
          whereArgs: ['automatic_backup_deleted'],
          orderBy: 'created_at DESC',
        );
        return rows.map(BackupRetentionEvent.fromMap).toList();
      }),
    );
final dishesProvider = FutureProvider<List<Dish>>(
  (ref) => ref.watch(dishRepositoryProvider).getAll(),
);
final aliasesProvider = FutureProvider<Map<String, String>>(
  (ref) => ref.watch(dishRepositoryProvider).getAliases(),
);
final assumedBasicsProvider = FutureProvider<List<AssumedBasic>>(
  (ref) => ref.watch(dishRepositoryProvider).getAssumedBasics(),
);
final ingredientCatalogProvider = FutureProvider<List<CatalogIngredient>>(
  (ref) => ref.watch(dishRepositoryProvider).getIngredientCatalog(),
);
final suggestionInputsProvider = FutureProvider<SuggestionInputs>((ref) async {
  final dishRepository = ref.watch(dishRepositoryProvider);
  final pantryRepository = ref.watch(pantryRepositoryProvider);
  final dishes = await dishRepository.getAll();
  final pantryItems = await pantryRepository.getAll();
  final aliases = await dishRepository.getAliases();
  final assumedBasics = await dishRepository.getAssumedBasics();
  return SuggestionInputs(
    dishes: dishes,
    pantryItems: pantryItems,
    aliases: aliases,
    assumedBasics: assumedBasics,
  );
});
