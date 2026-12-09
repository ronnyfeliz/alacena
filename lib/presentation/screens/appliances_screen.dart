import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../data/audio/sound_effects.dart';
import '../../domain/models.dart';
import '../../domain/models/appliance_models.dart';
import '../../domain/services/appliance_engine.dart';
import '../../domain/services/pantry_filter.dart';
import '../../domain/validation/input_validation.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/ext_localizations.dart';
import '../providers/app_providers.dart';
import '../providers/appliance_providers.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/app_toast.dart';
import '../widgets/image_viewer_dialog.dart';

/// Dedicated "Electrodomésticos" module with personal inventory, categorized
/// catalog, smart dish suggestions, and "Completa Tu Cocina" evaluation.
class AppliancesScreen extends ConsumerStatefulWidget {
  const AppliancesScreen({super.key});

  @override
  ConsumerState<AppliancesScreen> createState() => _AppliancesScreenState();
}

class _AppliancesScreenState extends ConsumerState<AppliancesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _mySearchController = TextEditingController();
  final Set<String> _inFlightDeleteIds = <String>{};
  String _query = '';
  String _myQuery = '';
  String _selectedCategory = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    _mySearchController.dispose();
    super.dispose();
  }

  void _playSound(AlacenaSound sound) {
    unawaited(ref.read(soundEffectsProvider).play(sound).catchError((_) {}));
  }

  Widget _buildTabLabel(
    IconData icon,
    String label, {
    int? badgeCount,
    Color? badgeColor,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17),
        const SizedBox(width: 6),
        Text(
          label,
          softWrap: false,
          maxLines: 1,
          overflow: TextOverflow.visible,
        ),
        if (badgeCount != null) ...[
          const SizedBox(width: 6),
          _CircularCounterBadge(
            key: const ValueKey('my_appliances_tab_badge'),
            count: badgeCount,
            color: badgeColor ?? AppTheme.avocado,
            size: 22,
          ),
        ],
      ],
    );
  }

  Future<void> _confirmAndDeleteAppliance(
    BuildContext context, {
    required KitchenAppliance appliance,
    required String locale,
    required ExtL10n ext,
    required AppLocalizations strings,
  }) async {
    if (!_inFlightDeleteIds.add(appliance.id)) return;
    try {
      final confirmed = await showAppConfirmDialog(
        context,
        title: ext.tr('deleteApplianceTitle'),
        message: ext.tr('deleteApplianceConfirm'),
        highlightText: appliance.localizedName(locale),
        cancelLabel: strings.cancel,
        confirmLabel: strings.delete,
        variant: AppDialogVariant.destructive,
        icon: Icons.delete_outline_rounded,
        confirmIcon: Icons.delete_outline_rounded,
      );
      if (!confirmed || !context.mounted) return;
      await ref.read(userAppliancesProvider.notifier).remove(appliance.id);
      _playSound(AlacenaSound.delete);
      if (context.mounted) {
        AppToast.show(
          context,
          message: ext.tr('applianceRemoved'),
          type: AppToastType.deleted,
        );
      }
    } catch (_) {
      _playSound(AlacenaSound.error);
      if (context.mounted) {
        AppToast.show(
          context,
          message: strings.toastActionFailed,
          type: AppToastType.error,
        );
      }
    } finally {
      _inFlightDeleteIds.remove(appliance.id);
    }
  }

  Future<void> _addApplianceToKitchen(
    BuildContext context, {
    required KitchenAppliance appliance,
    required ExtL10n ext,
    required AppLocalizations strings,
  }) async {
    try {
      await ref
          .read(userAppliancesProvider.notifier)
          .addOrIncrement(appliance.id);
      _playSound(AlacenaSound.success);
      if (context.mounted) {
        AppToast.show(
          context,
          message: ext.tr('applianceAdded'),
          type: AppToastType.success,
        );
      }
    } catch (_) {
      _playSound(AlacenaSound.error);
      if (context.mounted) {
        AppToast.show(
          context,
          message: strings.toastActionFailed,
          type: AppToastType.error,
        );
      }
    }
  }

  Future<void> _showCreateApplianceDialog(
    BuildContext context, {
    required String locale,
    required ExtL10n ext,
    required AppLocalizations strings,
  }) async {
    _playSound(AlacenaSound.click);
    final result = await showDialog<_ApplianceFormResult>(
      context: context,
      builder: (_) => _ApplianceFormDialog(
        locale: locale,
        ext: ext,
        strings: strings,
        onSound: _playSound,
      ),
    );
    if (result == null) return;
    try {
      await ref
          .read(userAppliancesProvider.notifier)
          .addOrIncrement(
            result.appliance.id,
            quantity: result.quantity,
            brand: result.brand,
            notes: result.notes,
            price: result.price,
            ageValue: result.ageValue,
            ageUnit: result.ageUnit,
          );
      _playSound(AlacenaSound.success);
      if (context.mounted) {
        AppToast.show(
          context,
          message: ext.tr('applianceAdded'),
          type: AppToastType.success,
        );
      }
    } catch (_) {
      _playSound(AlacenaSound.error);
      if (context.mounted) {
        AppToast.show(
          context,
          message: strings.toastActionFailed,
          type: AppToastType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final locale = strings.localeName;
    final ext = ExtL10n.of(locale);
    final owned = ref.watch(userAppliancesProvider);
    final ownedMap = {for (final item in owned) item.applianceId: item};
    final ownedIds = ownedMap.keys.toSet();
    final engine = ref.read(applianceEngineProvider);
    final dishes =
        ref.watch(dishesProvider).asData?.value ?? const <Dish>[];
    final suggestionInputs = ref.watch(suggestionInputsProvider).asData?.value;

    final recommendedDishes = suggestionInputs == null || ownedIds.isEmpty
        ? const <DishMatch>[]
        : engine.recommendForOwnedAppliances(
            ref
                .read(suggestionEngineProvider)
                .rank(
                  dishes: suggestionInputs.dishes,
                  pantryNames: [
                    ...suggestionInputs.pantryItems.map((e) => e.name),
                    ...suggestionInputs.assumedBasics
                        .where((b) => b.enabled)
                        .map((b) => b.name),
                  ],
                  aliases: suggestionInputs.aliases,
                  at: DateTime.now(),
                  includeAllMeals: true,
                ),
            ownedIds,
            limit: 6,
          );

    final missingRecs = engine.buildCompleteYourKitchen(dishes, ownedIds);

    final categories = <String>{
      for (final a in kKitchenAppliancesCatalog) a.localizedCategory(locale),
    }.toList()..sort();

    final normalizedQuery = normalizePantrySearchText(_query);
    final filteredCatalog = kKitchenAppliancesCatalog.where((a) {
      if (_selectedCategory != 'all' &&
          a.localizedCategory(locale) != _selectedCategory) {
        return false;
      }
      if (normalizedQuery.isNotEmpty) {
        final haystack = normalizePantrySearchText(
          '${a.localizedName(locale)} ${a.localizedCategory(locale)} '
          '${a.localizedDescription(locale)} ${a.nameEs} ${a.nameEn} '
          '${a.categoryEs} ${a.categoryEn}',
        );
        return haystack.contains(normalizedQuery);
      }
      return true;
    }).toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          key: const ValueKey('register_appliance_fab'),
          onPressed: () => _showCreateApplianceDialog(
            context,
            locale: locale,
            ext: ext,
            strings: strings,
          ),
          icon: const Icon(Icons.add),
          label: Text(ext.tr('addToMyKitchen')),
        ),
        appBar: AppBar(
          title: Text(ext.tr('appliancesScreenTitle')),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            labelPadding: const EdgeInsets.symmetric(horizontal: 10),
            indicatorWeight: 3,
            onTap: (_) => _playSound(AlacenaSound.click),
            tabs: [
              Tab(
                key: const ValueKey('my_appliances_tab'),
                child: _buildTabLabel(
                  Icons.kitchen_outlined,
                  ext.tr('myKitchenTabTitle'),
                  badgeCount: owned.length,
                  badgeColor: owned.isEmpty
                      ? Theme.of(context).colorScheme.outline
                      : AppTheme.avocado,
                ),
              ),
              Tab(
                key: const ValueKey('appliances_catalog_tab'),
                child: _buildTabLabel(
                  Icons.grid_view_outlined,
                  ext.tr('catalogTab'),
                ),
              ),
              Tab(
                key: const ValueKey('complete_kitchen_tab'),
                child: _buildTabLabel(
                  Icons.auto_awesome_outlined,
                  ext.tr('completeKitchenTab'),
                ),
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildMyAppliancesTab(
              context,
              owned: owned,
              recommendedDishes: recommendedDishes,
              locale: locale,
              ext: ext,
              strings: strings,
            ),
            _buildCatalogTab(
              context,
              filteredCatalog: filteredCatalog,
              categories: categories,
              ownedMap: ownedMap,
              locale: locale,
              ext: ext,
              strings: strings,
            ),
            _buildCompleteYourKitchenTab(
              context,
              recommendations: missingRecs,
              locale: locale,
              ext: ext,
              strings: strings,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyAppliancesTab(
    BuildContext context, {
    required List<UserAppliance> owned,
    required List<DishMatch> recommendedDishes,
    required String locale,
    required ExtL10n ext,
    required AppLocalizations strings,
  }) {
    final theme = Theme.of(context);
    if (owned.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: AppTheme.innovatechBlue.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.blender_outlined,
                        size: 36,
                        color: AppTheme.innovatechBlue,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      ext.tr('noAppliancesYet'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ext.tr('browseCatalogHint'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () =>
                          DefaultTabController.of(context).animateTo(1),
                      icon: const Icon(Icons.add_circle_outline),
                      label: Text(ext.tr('catalogTab')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final totalUnits = owned.fold<int>(0, (sum, item) => sum + item.quantity);
    final progress = owned.length / kKitchenAppliancesCatalog.length;
    final normMyQuery = normalizePantrySearchText(_myQuery);
    final visibleOwned = owned.where((entry) {
      final appliance = kKitchenAppliancesById[entry.applianceId];
      if (appliance == null) return false;
      if (normMyQuery.isEmpty) return true;
      final haystack = normalizePantrySearchText(
        '${appliance.localizedName(locale)} ${appliance.localizedCategory(locale)} '
        '${appliance.nameEs} ${appliance.nameEn} '
        '${entry.brand ?? ''} ${entry.notes ?? ''}',
      );
      return haystack.contains(normMyQuery);
    }).toList();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.black,
                    AppTheme.innovatechDark,
                    AppTheme.innovatechDarkSurface,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.innovatechCyan.withValues(alpha: 0.42),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppTheme.innovatechCyan.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.kitchen_outlined,
                          color: AppTheme.innovatechCyan,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ext.tr('myKitchenTabTitle'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 12,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                _HeroCounterPill(
                                  label: ext.tr('appliancesScreenTitle'),
                                  count: owned.length,
                                  color: AppTheme.innovatechCyan,
                                  foregroundColor: AppTheme.innovatechDark,
                                ),
                                _HeroCounterPill(
                                  label: ext.tr('unitsLabel'),
                                  count: totalUnits,
                                  color: AppTheme.avocado,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: Colors.white.withValues(alpha: 0.14),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppTheme.innovatechCyan,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                key: const ValueKey('my_appliances_search_field'),
                controller: _mySearchController,
                onChanged: (v) => setState(() => _myQuery = v),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: ext.tr('searchAppliancesHint'),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  suffixIcon: _myQuery.isNotEmpty
                      ? IconButton(
                          tooltip: strings.clearSearch,
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _playSound(AlacenaSound.click);
                            _mySearchController.clear();
                            setState(() => _myQuery = '');
                          },
                        )
                      : null,
                ),
              ),
            ),
            if (visibleOwned.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 40,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      ext.tr('noAppliancesFound'),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () {
                        _playSound(AlacenaSound.click);
                        _mySearchController.clear();
                        setState(() => _myQuery = '');
                      },
                      icon: const Icon(Icons.filter_alt_off_outlined),
                      label: Text(strings.clearFilters),
                    ),
                  ],
                ),
              )
            else
              for (final entry in visibleOwned)
                if (kKitchenAppliancesById[entry.applianceId] != null)
                  _buildOwnedCard(
                    context,
                    appliance: kKitchenAppliancesById[entry.applianceId]!,
                    userAppliance: entry,
                    locale: locale,
                    ext: ext,
                    strings: strings,
                  ),
            if (recommendedDishes.isNotEmpty) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(
                    Icons.restaurant_menu_outlined,
                    size: 20,
                    color: AppTheme.avocado,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      ext.tr('recommendedForEquipment'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _CircularCounterBadge(
                    count: recommendedDishes.length,
                    color: AppTheme.avocado,
                    size: 22,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final match in recommendedDishes)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.avocado.withValues(alpha: 0.14),
                      foregroundColor: AppTheme.avocado,
                      child: const Icon(Icons.restaurant_menu),
                    ),
                    title: Text(
                      match.dish.localizedName(locale),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(strings.matchPercentage(match.percent)),
                    trailing: const Icon(
                      Icons.check_circle,
                      color: AppTheme.avocado,
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOwnedCard(
    BuildContext context, {
    required KitchenAppliance appliance,
    required UserAppliance userAppliance,
    required String locale,
    required ExtL10n ext,
    required AppLocalizations strings,
  }) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: appliance.accentColor.withValues(alpha: 0.30),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ApplianceAvatar(appliance: appliance, locale: locale, size: 58),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          appliance.localizedName(locale),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      _CircularCounterBadge(
                        key: ValueKey('appliance_qty_badge_${appliance.id}'),
                        count: userAppliance.quantity,
                        color: userAppliance.quantity > 1
                            ? AppTheme.innovatechBlue
                            : AppTheme.avocado,
                        size: 26,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: appliance.accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          appliance.localizedCategory(locale),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: appliance.accentColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (userAppliance.brand != null &&
                          userAppliance.brand!.trim().isNotEmpty)
                        _OwnedMetaChip(
                          icon: Icons.verified_outlined,
                          label: userAppliance.brand!.trim(),
                          color: appliance.accentColor,
                        ),
                      if (userAppliance.price != null)
                        _OwnedMetaChip(
                          icon: Icons.payments_outlined,
                          label: _formatCurrency(locale, userAppliance.price!),
                          color: AppTheme.avocado,
                        ),
                      if (userAppliance.ageValue != null &&
                          userAppliance.ageUnit != null)
                        _OwnedMetaChip(
                          icon: Icons.schedule_outlined,
                          label: _formatAge(
                            ext,
                            locale,
                            userAppliance.ageValue!,
                            userAppliance.ageUnit!,
                          ),
                          color: AppTheme.innovatechBlue,
                        ),
                    ],
                  ),
                  if (userAppliance.notes != null &&
                      userAppliance.notes!.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      userAppliance.notes!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 4),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  key: ValueKey('edit_appliance_${appliance.id}'),
                  tooltip: strings.edit,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _showEditApplianceDialog(
                    context,
                    appliance: appliance,
                    current: userAppliance,
                    locale: locale,
                    ext: ext,
                    strings: strings,
                  ),
                ),
                IconButton(
                  key: ValueKey('delete_appliance_${appliance.id}'),
                  tooltip: strings.delete,
                  color: theme.colorScheme.error,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmAndDeleteAppliance(
                    context,
                    appliance: appliance,
                    locale: locale,
                    ext: ext,
                    strings: strings,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCatalogTab(
    BuildContext context, {
    required List<KitchenAppliance> filteredCatalog,
    required List<String> categories,
    required Map<String, UserAppliance> ownedMap,
    required String locale,
    required ExtL10n ext,
    required AppLocalizations strings,
  }) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                key: const ValueKey('appliances_search_field'),
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: ext.tr('searchApplianceHint'),
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          tooltip: strings.clearSearch,
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(strings.allFilter),
                        selected: _selectedCategory == 'all',
                        onSelected: (_) {
                          _playSound(AlacenaSound.click);
                          setState(() => _selectedCategory = 'all');
                        },
                      ),
                    ),
                    for (final cat in categories)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: _selectedCategory == cat,
                          onSelected: (_) {
                            _playSound(AlacenaSound.click);
                            setState(() => _selectedCategory = cat);
                          },
                        ),
                      ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filteredCatalog.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 46,
                            color: theme.colorScheme.outline,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            ext.tr('noAppliancesFound'),
                            textAlign: TextAlign.center,
                          ),
                          if (_query.isNotEmpty ||
                              _selectedCategory != 'all') ...[
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _query = '';
                                  _selectedCategory = 'all';
                                });
                              },
                              icon: const Icon(Icons.filter_alt_off_outlined),
                              label: Text(strings.clearFilters),
                            ),
                          ],
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: filteredCatalog.length,
                      itemBuilder: (context, index) {
                        final appliance = filteredCatalog[index];
                        final owned = ownedMap[appliance.id];
                        final isOwned = owned != null;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: BorderSide(
                              color: isOwned
                                  ? AppTheme.avocado.withValues(alpha: 0.45)
                                  : theme.colorScheme.outlineVariant
                                        .withValues(alpha: 0.45),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _ApplianceAvatar(
                                  appliance: appliance,
                                  locale: locale,
                                  size: 64,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              appliance.localizedName(locale),
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                            ),
                                          ),
                                          if (isOwned)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppTheme.avocado
                                                    .withValues(alpha: 0.14),
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(
                                                    Icons.check_circle,
                                                    size: 13,
                                                    color: AppTheme.avocado,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    owned.quantity > 1
                                                        ? '${ext.tr('ownedLabel')} ×${owned.quantity}'
                                                        : ext.tr('ownedLabel'),
                                                    style: const TextStyle(
                                                      color: AppTheme.avocado,
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        appliance.localizedCategory(locale),
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                              color: appliance.accentColor,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        appliance.localizedDescription(locale),
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(height: 1.35),
                                      ),
                                      const SizedBox(height: 10),
                                      Align(
                                        alignment:
                                            AlignmentDirectional.centerEnd,
                                        child: isOwned
                                            ? OutlinedButton.icon(
                                                onPressed: () =>
                                                    _showEditApplianceDialog(
                                                      context,
                                                      appliance: appliance,
                                                      current: owned,
                                                      locale: locale,
                                                      ext: ext,
                                                      strings: strings,
                                                    ),
                                                icon: const Icon(
                                                  Icons.edit_outlined,
                                                  size: 18,
                                                ),
                                                label: Text(
                                                  ext.tr('manageAction'),
                                                ),
                                              )
                                            : FilledButton.tonalIcon(
                                                key: ValueKey(
                                                  'add_appliance_${appliance.id}',
                                                ),
                                                onPressed: () =>
                                                    _addApplianceToKitchen(
                                                      context,
                                                      appliance: appliance,
                                                      ext: ext,
                                                      strings: strings,
                                                    ),
                                                icon: const Icon(
                                                  Icons.add,
                                                  size: 18,
                                                ),
                                                label: Text(
                                                  ext.tr('addAction'),
                                                ),
                                              ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompleteYourKitchenTab(
    BuildContext context, {
    required List<MissingApplianceRecommendation> recommendations,
    required String locale,
    required ExtL10n ext,
    required AppLocalizations strings,
  }) {
    if (recommendations.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    size: 48,
                    color: AppTheme.avocado,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    ext.tr('allAppliancesOwned'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    String tierLabel(ApplianceTier tier) => ext.applianceTier(tier);

    Color tierColor(ApplianceTier tier) => switch (tier) {
      ApplianceTier.essential => AppTheme.avocado,
      ApplianceTier.useful => AppTheme.innovatechBlue,
      ApplianceTier.optional => AppTheme.terracotta,
    };

    IconData tierIcon(ApplianceTier tier) => switch (tier) {
      ApplianceTier.essential => Icons.star_rounded,
      ApplianceTier.useful => Icons.auto_awesome_outlined,
      ApplianceTier.optional => Icons.extension_outlined,
    };

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final tier in ApplianceTier.values) ...[
              if (recommendations.any((r) => r.appliance.tier == tier)) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 10),
                  child: Row(
                    children: [
                      Icon(tierIcon(tier), size: 20, color: tierColor(tier)),
                      const SizedBox(width: 8),
                      Text(
                        tierLabel(tier),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: tierColor(tier),
                        ),
                      ),
                    ],
                  ),
                ),
                for (final rec in recommendations.where(
                  (r) => r.appliance.tier == tier,
                ))
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(
                        color: tierColor(tier).withValues(alpha: 0.30),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _ApplianceAvatar(
                                appliance: rec.appliance,
                                locale: locale,
                                size: 58,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      rec.appliance.localizedName(locale),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      rec.appliance.localizedCategory(locale),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: rec.appliance.accentColor,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              if (rec.compatibleDishCount > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tierColor(tier)
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    ext.tr('recipesCountChip', {
                                      'count': rec.compatibleDishCount,
                                    }),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: tierColor(tier),
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${ext.tr('mainUtilityLabel')}: ${rec.appliance.localizedUtility(locale)}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${ext.tr('preparationsLabel')}: ${rec.appliance.localizedPreparations(locale)}',
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${ext.tr('benefitLabel')}: ${rec.appliance.localizedBenefit(locale)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: FilledButton.tonalIcon(
                              onPressed: () => _addApplianceToKitchen(
                                context,
                                appliance: rec.appliance,
                                ext: ext,
                                strings: strings,
                              ),
                              icon: const Icon(Icons.add, size: 18),
                              label: Text(ext.tr('addToMyKitchen')),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showEditApplianceDialog(
    BuildContext context, {
    required KitchenAppliance appliance,
    required UserAppliance current,
    required String locale,
    required ExtL10n ext,
    required AppLocalizations strings,
  }) async {
    _playSound(AlacenaSound.click);
    final result = await showDialog<_ApplianceFormResult>(
      context: context,
      builder: (_) => _ApplianceFormDialog(
        initialAppliance: appliance,
        current: current,
        locale: locale,
        ext: ext,
        strings: strings,
        onSound: _playSound,
      ),
    );
    if (result != null) {
      try {
        await ref
            .read(userAppliancesProvider.notifier)
            .updateAppliance(
              appliance.id,
              quantity: result.quantity,
              brand: result.brand,
              clearBrand: result.brand == null,
              notes: result.notes,
              price: result.price,
              clearPrice: result.price == null,
              ageValue: result.ageValue,
              ageUnit: result.ageUnit,
              clearTime: result.ageValue == null,
            );
        _playSound(AlacenaSound.success);
        if (context.mounted) {
          AppToast.show(
            context,
            message: strings.toastChangesSaved,
            type: AppToastType.success,
          );
        }
      } catch (_) {
        _playSound(AlacenaSound.error);
        if (context.mounted) {
          AppToast.show(
            context,
            message: strings.toastActionFailed,
            type: AppToastType.error,
          );
        }
      }
    }
  }
}

typedef _ApplianceFormResult = ({
  KitchenAppliance appliance,
  int quantity,
  String? brand,
  String? notes,
  double? price,
  double? ageValue,
  ApplianceAgeUnit? ageUnit,
});

class _ApplianceFormDialog extends StatefulWidget {
  const _ApplianceFormDialog({
    this.initialAppliance,
    this.current,
    required this.locale,
    required this.ext,
    required this.strings,
    required this.onSound,
  });

  final KitchenAppliance? initialAppliance;
  final UserAppliance? current;
  final String locale;
  final ExtL10n ext;
  final AppLocalizations strings;
  final void Function(AlacenaSound sound) onSound;

  @override
  State<_ApplianceFormDialog> createState() => _ApplianceFormDialogState();
}

class _ApplianceFormDialogState extends State<_ApplianceFormDialog> {
  static const List<String> _commonBrands = [
    'LG',
    'Daewoo',
    'Tecnomaster',
    'Samsung',
    'Oster',
  ];

  KitchenAppliance? _selectedAppliance;
  late int _quantity;
  late final TextEditingController _brandController;
  late final TextEditingController _notesController;
  late final TextEditingController _priceController;
  late final TextEditingController _timeController;
  late ApplianceAgeUnit _selectedUnit;
  String? _applianceError;
  String? _priceError;
  String? _timeError;

  bool get _isCreate => widget.initialAppliance == null;

  @override
  void initState() {
    super.initState();
    _selectedAppliance = widget.initialAppliance;
    _quantity = widget.current?.quantity ?? 1;
    _brandController = TextEditingController(text: widget.current?.brand ?? '');
    _notesController = TextEditingController(text: widget.current?.notes ?? '');
    _priceController = TextEditingController(
      text: widget.current?.price == null
          ? ''
          : _formatEditableNumber(widget.current!.price!),
    );
    _timeController = TextEditingController(
      text: widget.current?.ageValue == null
          ? ''
          : _formatEditableNumber(widget.current!.ageValue!),
    );
    _selectedUnit = widget.current?.ageUnit ?? ApplianceAgeUnit.years;
  }

  @override
  void dispose() {
    _brandController.dispose();
    _notesController.dispose();
    _priceController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appliance = _selectedAppliance;
    final accent = appliance?.accentColor ?? AppTheme.innovatechBlue;
    final ext = widget.ext;
    final strings = widget.strings;
    return AlertDialog(
      shape: appDialogShape(
        theme,
        accentBorder: accent.withValues(alpha: 0.35),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      title: appliance != null
          ? Row(
              children: [
                _ApplianceAvatar(
                  appliance: appliance,
                  locale: widget.locale,
                  size: 46,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appliance.localizedName(widget.locale),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        appliance.localizedCategory(widget.locale),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: appliance.accentColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppTheme.innovatechBlue.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.blender_outlined,
                    color: AppTheme.innovatechBlue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    ext.tr('registerApplianceTitle'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isCreate) ...[
                DropdownButtonFormField<KitchenAppliance>(
                  key: const ValueKey('appliance_type_dropdown'),
                  initialValue: _selectedAppliance,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: ext.tr('appliancesScreenTitle'),
                    prefixIcon: const Icon(Icons.kitchen_outlined),
                    border: const OutlineInputBorder(),
                    isDense: true,
                    errorText: _applianceError,
                  ),
                  items: [
                    for (final item in kKitchenAppliancesCatalog)
                      DropdownMenuItem<KitchenAppliance>(
                        value: item,
                        child: Text(
                          item.localizedName(widget.locale),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    widget.onSound(AlacenaSound.click);
                    setState(() {
                      _selectedAppliance = value;
                      _applianceError = null;
                    });
                  },
                ),
                const SizedBox(height: 12),
              ],
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.45,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      ext.tr('unitsLabel'),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: strings.delete,
                          onPressed: _quantity > 1
                              ? () {
                                  widget.onSound(AlacenaSound.click);
                                  setState(() => _quantity--);
                                }
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        _CircularCounterBadge(
                          count: _quantity,
                          color: AppTheme.avocado,
                          size: 26,
                        ),
                        IconButton(
                          tooltip: strings.addItem,
                          onPressed: _quantity < 99
                              ? () {
                                  widget.onSound(AlacenaSound.click);
                                  setState(() => _quantity++);
                                }
                              : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('appliance_brand_field'),
                controller: _brandController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: ext.tr('applianceBrandLabel'),
                  hintText: ext.tr('optionalFieldHint'),
                  helperText: ext.tr('applianceBrandOptionalHint'),
                  prefixIcon: const Icon(Icons.verified_outlined),
                  border: const OutlineInputBorder(),
                  isDense: true,
                  suffixIcon: _brandController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: strings.close,
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            widget.onSound(AlacenaSound.click);
                            setState(() => _brandController.clear());
                          },
                        ),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final suggested in _commonBrands)
                    ChoiceChip(
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      label: Text(suggested),
                      selected:
                          _brandController.text.trim().toLowerCase() ==
                          suggested.toLowerCase(),
                      onSelected: (selected) {
                        widget.onSound(AlacenaSound.click);
                        setState(() {
                          _brandController.text = selected ? suggested : '';
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: strings.noteLabel,
                  hintText: ext.tr('optionalFieldHint'),
                  prefixIcon: const Icon(Icons.note_alt_outlined),
                  border: const OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.45,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: AppTheme.innovatechBlue,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            ext.tr('additionalInfoSection'),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const ValueKey('appliance_price_field'),
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: ext.tr('appliancePriceLabel'),
                        hintText: ext.tr('optionalFieldHint'),
                        prefixIcon: const Icon(Icons.payments_outlined),
                        prefixText: 'RD\$ ',
                        border: const OutlineInputBorder(),
                        isDense: true,
                        errorText: _priceError,
                      ),
                      onChanged: (_) {
                        if (_priceError != null) {
                          setState(() => _priceError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const ValueKey('appliance_time_field'),
                      controller: _timeController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: ext.tr('applianceTimeLabel'),
                        hintText: ext.tr('optionalFieldHint'),
                        prefixIcon: const Icon(Icons.schedule_outlined),
                        suffixText: _selectedUnit == ApplianceAgeUnit.years
                            ? ext.tr('unitYears')
                            : ext.tr('unitMonths'),
                        border: const OutlineInputBorder(),
                        isDense: true,
                        errorText: _timeError,
                      ),
                      onChanged: (_) {
                        if (_timeError != null) {
                          setState(() => _timeError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        ChoiceChip(
                          key: const ValueKey('appliance_time_unit_years'),
                          label: Text(ext.tr('unitYears')),
                          selected: _selectedUnit == ApplianceAgeUnit.years,
                          onSelected: (_) {
                            widget.onSound(AlacenaSound.click);
                            setState(
                              () => _selectedUnit = ApplianceAgeUnit.years,
                            );
                          },
                        ),
                        ChoiceChip(
                          key: const ValueKey('appliance_time_unit_months'),
                          label: Text(ext.tr('unitMonths')),
                          selected: _selectedUnit == ApplianceAgeUnit.months,
                          onSelected: (_) {
                            widget.onSound(AlacenaSound.click);
                            setState(
                              () => _selectedUnit = ApplianceAgeUnit.months,
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      actions: [
        TextButton.icon(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close, size: 18),
          label: Text(strings.cancel),
        ),
        FilledButton.icon(
          onPressed: () {
            final nextPrice = _parseOptionalNonNegative(_priceController.text);
            final nextTime = _parseOptionalNonNegative(_timeController.text);
            if (_selectedAppliance == null ||
                !nextPrice.valid ||
                !nextTime.valid) {
              widget.onSound(AlacenaSound.error);
              setState(() {
                _applianceError = _selectedAppliance == null
                    ? ext.tr('selectApplianceRequired')
                    : null;
                _priceError = nextPrice.valid
                    ? null
                    : ext.tr('invalidPriceError');
                _timeError = nextTime.valid ? null : ext.tr('invalidTimeError');
              });
              return;
            }
            final cleanBrand = _brandController.text.trim();
            Navigator.of(context).pop((
              appliance: _selectedAppliance!,
              quantity: _quantity,
              brand: cleanBrand.isEmpty ? null : cleanBrand,
              notes: _notesController.text,
              price: nextPrice.value,
              ageValue: nextTime.value,
              ageUnit: nextTime.value == null ? null : _selectedUnit,
            ));
          },
          icon: const Icon(Icons.save_outlined, size: 18),
          label: Text(strings.save),
        ),
      ],
    );
  }
}

({bool valid, double? value}) _parseOptionalNonNegative(String raw) {
  final normalized = normalizeDecimalDigits(raw.trim());
  if (normalized.isEmpty) return (valid: true, value: null);
  final candidate = normalized.replaceAll(',', '.');
  if (RegExp(r'^-').hasMatch(candidate)) {
    return (valid: false, value: null);
  }
  final parsed = double.tryParse(candidate);
  if (parsed == null || !parsed.isFinite || parsed < 0 || parsed > 100000000) {
    return (valid: false, value: null);
  }
  return (valid: true, value: parsed);
}

String _formatEditableNumber(double value) {
  if ((value - value.roundToDouble()).abs() < 1e-6) {
    return value.round().toString();
  }
  return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
}

String _formatCurrency(String locale, double amount) {
  final effectiveLocale = locale == 'es' ? 'es_419' : locale;
  final isWhole = (amount - amount.roundToDouble()).abs() < 1e-6;
  final formatter = isWhole
      ? NumberFormat('#,##0', effectiveLocale)
      : NumberFormat('#,##0.00', effectiveLocale);
  return 'RD\$ ${formatter.format(amount)}';
}

String _formatAge(
  ExtL10n ext,
  String locale,
  double value,
  ApplianceAgeUnit unit,
) {
  final formatted = (value - value.roundToDouble()).abs() < 1e-6
      ? NumberFormat.decimalPattern(locale).format(value.round())
      : NumberFormat.decimalPattern(locale).format(value);
  final isOne = (value - 1.0).abs() < 1e-6;
  final unitText = switch (unit) {
    ApplianceAgeUnit.years =>
      isOne ? ext.tr('unitYearSingular') : ext.tr('unitYears'),
    ApplianceAgeUnit.months =>
      isOne ? ext.tr('unitMonthSingular') : ext.tr('unitMonths'),
  };
  return '$formatted $unitText';
}

class _HeroCounterPill extends StatelessWidget {
  const _HeroCounterPill({
    required this.label,
    required this.count,
    required this.color,
    this.foregroundColor = Colors.white,
  });

  final String label;
  final int count;
  final Color color;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
              fontSize: 12.5,
            ),
          ),
        ),
        const SizedBox(width: 6),
        _CircularCounterBadge(
          count: count,
          color: color,
          foregroundColor: foregroundColor,
          size: 22,
        ),
      ],
    );
  }
}

class _CircularCounterBadge extends StatelessWidget {
  const _CircularCounterBadge({
    super.key,
    required this.count,
    required this.color,
    this.foregroundColor = Colors.white,
    this.size = 24,
  });

  final int count;
  final Color color;
  final Color foregroundColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: size, minHeight: size),
      padding: EdgeInsets.symmetric(horizontal: count >= 100 ? 6 : 4),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        '$count',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: foregroundColor,
          fontSize: size * 0.50,
          fontWeight: FontWeight.w800,
          height: 1.0,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _OwnedMetaChip extends StatelessWidget {
  const _OwnedMetaChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplianceAvatar extends StatelessWidget {
  const _ApplianceAvatar({
    required this.appliance,
    this.locale,
    this.size = 48,
  });

  final KitchenAppliance appliance;
  final String? locale;
  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = (size * 0.24).clamp(10.0, 16.0);
    final activeLocale =
        locale ?? Localizations.localeOf(context).languageCode;
    final title = appliance.localizedName(activeLocale);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: () => showZoomableImageViewer(
          context,
          source: ImageViewerSource.asset(appliance.photoAsset),
          title: title,
        ),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: appliance.accentColor.withValues(alpha: 0.4),
              width: 1.2,
            ),
            color: appliance.accentColor.withValues(alpha: 0.12),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                appliance.photoAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Center(
                  child: Icon(
                    appliance.icon,
                    color: appliance.accentColor,
                    size: size * 0.54,
                  ),
                ),
              ),
              Positioned(
                right: 3,
                bottom: 3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.54),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.zoom_in_rounded,
                      size: 11,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
