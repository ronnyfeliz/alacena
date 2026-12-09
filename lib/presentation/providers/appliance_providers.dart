import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/appliance_models.dart';
import '../../domain/services/appliance_engine.dart';

const String kUserAppliancesPrefsKey = 'alacena_user_appliances_v1';

final applianceEngineProvider = Provider<ApplianceEngine>(
  (_) => const ApplianceEngine(),
);

/// Manages the user's registered kitchen appliances with offline persistence.
class UserAppliancesNotifier extends Notifier<List<UserAppliance>> {
  @override
  List<UserAppliance> build() {
    _loadFromPrefs();
    return const [];
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(kUserAppliancesPrefsKey);
      if (raw == null || raw.trim().isEmpty) return;
      final decoded = (jsonDecode(raw) as List<Object?>)
          .whereType<Map<String, Object?>>()
          .map(UserAppliance.fromJson)
          .where((item) => kKitchenAppliancesById.containsKey(item.applianceId))
          .toList();
      state = _deduplicate(decoded);
    } catch (_) {}
  }

  Future<void> _persist(List<UserAppliance> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        kUserAppliancesPrefsKey,
        jsonEncode(items.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  List<UserAppliance> _deduplicate(List<UserAppliance> items) {
    final map = <String, UserAppliance>{};
    for (final item in items) {
      map[item.applianceId] = item;
    }
    return map.values.toList();
  }

  /// Adds an appliance or increments its quantity if already registered,
  /// preventing duplicate entries.
  Future<void> addOrIncrement(
    String applianceId, {
    int quantity = 1,
    String? brand,
    String? notes,
    double? price,
    double? ageValue,
    ApplianceAgeUnit? ageUnit,
  }) async {
    if (!kKitchenAppliancesById.containsKey(applianceId)) return;
    final cleanQty = quantity.clamp(1, 99);
    final rawBrand = brand?.trim();
    final safeBrand = (rawBrand == null || rawBrand.isEmpty) ? null : rawBrand;
    final safePrice = price != null && price.isFinite && price >= 0
        ? price
        : null;
    final safeAge = ageValue != null && ageValue.isFinite && ageValue >= 0
        ? ageValue
        : null;
    final existingIdx = state.indexWhere((e) => e.applianceId == applianceId);
    final next = List<UserAppliance>.of(state);
    if (existingIdx >= 0) {
      final current = next[existingIdx];
      next[existingIdx] = current.copyWith(
        quantity: (current.quantity + cleanQty).clamp(1, 99),
        brand: safeBrand ?? current.brand,
        notes: (notes != null && notes.trim().isNotEmpty)
            ? notes.trim()
            : current.notes,
        price: safePrice ?? current.price,
        ageValue: safeAge ?? current.ageValue,
        ageUnit: safeAge != null ? (ageUnit ?? ApplianceAgeUnit.years) : current.ageUnit,
      );
    } else {
      next.add(
        UserAppliance(
          applianceId: applianceId,
          quantity: cleanQty,
          brand: safeBrand,
          notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
          addedAt: DateTime.now(),
          price: safePrice,
          ageValue: safeAge,
          ageUnit: safeAge != null ? (ageUnit ?? ApplianceAgeUnit.years) : null,
        ),
      );
    }
    state = next;
    await _persist(next);
  }

  /// Updates quantity, optional brand, notes, and acquisition info for a
  /// registered appliance.
  Future<void> updateAppliance(
    String applianceId, {
    required int quantity,
    String? brand,
    bool clearBrand = false,
    String? notes,
    double? price,
    bool clearPrice = false,
    double? ageValue,
    ApplianceAgeUnit? ageUnit,
    bool clearTime = false,
  }) async {
    final existingIdx = state.indexWhere((e) => e.applianceId == applianceId);
    if (existingIdx < 0) return;
    final cleanBrand = brand?.trim();
    final cleanNotes = notes?.trim();
    final safePrice = price != null && price.isFinite && price >= 0
        ? price
        : null;
    final safeAge = ageValue != null && ageValue.isFinite && ageValue >= 0
        ? ageValue
        : null;
    final next = List<UserAppliance>.of(state);
    next[existingIdx] = next[existingIdx].copyWith(
      quantity: quantity.clamp(1, 99),
      brand: cleanBrand,
      clearBrand: clearBrand || cleanBrand == null || cleanBrand.isEmpty,
      notes: cleanNotes,
      clearNotes: cleanNotes == null || cleanNotes.isEmpty,
      price: safePrice,
      clearPrice: clearPrice || safePrice == null,
      ageValue: safeAge,
      ageUnit: safeAge != null ? (ageUnit ?? ApplianceAgeUnit.years) : null,
      clearTime: clearTime || safeAge == null,
    );
    state = next;
    await _persist(next);
  }

  /// Removes an appliance from the user's inventory.
  Future<void> remove(String applianceId) async {
    final next = state.where((e) => e.applianceId != applianceId).toList();
    state = next;
    await _persist(next);
  }
}

final userAppliancesProvider =
    NotifierProvider<UserAppliancesNotifier, List<UserAppliance>>(
      UserAppliancesNotifier.new,
    );
