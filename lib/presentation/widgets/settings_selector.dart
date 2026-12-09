import 'package:flutter/material.dart';

import '../../data/audio/sound_effects.dart';
import '../../l10n/app_localizations.dart';
import '../providers/app_providers.dart';

/// Option descriptor for [SettingsSelectorTile].
class SettingsSelectorOption<T> {
  const SettingsSelectorOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.category,
    this.icon,
  });

  final T value;
  final String label;
  final String? subtitle;
  final String? category;
  final IconData? icon;
}

/// Unified, accessible, theme-aware selector control for Settings screens.
///
/// Replaces inconsistent inline [DropdownButton]s with a modern card-styled
/// trigger that supports hover/focus states, selected badges, optional
/// categories, and live search for large option lists (such as languages or
/// retention counts). Adapts cleanly between mobile bottom sheets and desktop
/// centered dialogs.
class SettingsSelectorTile<T> extends StatelessWidget {
  const SettingsSelectorTile({
    super.key,
    required this.title,
    required this.icon,
    required this.value,
    required this.options,
    required this.onSelected,
    this.subtitle,
    this.enabled = true,
    this.searchable,
    this.selectorKey,
  });

  final String title;
  final IconData icon;
  final T value;
  final List<SettingsSelectorOption<T>> options;
  final ValueChanged<T> onSelected;
  final String? subtitle;
  final bool enabled;
  final bool? searchable;
  final Key? selectorKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final selected = options.firstWhere(
      (opt) => opt.value == value,
      orElse: () => options.first,
    );

    return Opacity(
      opacity: enabled ? 1.0 : 0.5,
      child: InkWell(
        key: selectorKey,
        borderRadius: BorderRadius.circular(14),
        onTap: enabled ? () => _openSelector(context, selected) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: colors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: colors.outline.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          selected.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.expand_more_rounded,
                        size: 18,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openSelector(
    BuildContext context,
    SettingsSelectorOption<T> current,
  ) async {
    playContextSound(context, AlacenaSound.popup);
    final isWide = MediaQuery.sizeOf(context).width >= 720;
    final showSearch = searchable ?? (options.length >= 8);
    T? chosen;

    if (isWide) {
      chosen = await showDialog<T>(
        context: context,
        builder: (ctx) => Dialog(
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460, maxHeight: 560),
            child: _SettingsSelectorBody<T>(
              title: title,
              currentValue: current.value,
              options: options,
              showSearch: showSearch,
            ),
          ),
        ),
      );
    } else {
      chosen = await showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(ctx).height * 0.72,
            ),
            child: _SettingsSelectorBody<T>(
              title: title,
              currentValue: current.value,
              options: options,
              showSearch: showSearch,
            ),
          ),
        ),
      );
    }

    if (chosen != null && chosen != value) {
      onSelected(chosen);
    }
  }
}

class _SettingsSelectorBody<T> extends StatefulWidget {
  const _SettingsSelectorBody({
    required this.title,
    required this.currentValue,
    required this.options,
    required this.showSearch,
  });

  final String title;
  final T currentValue;
  final List<SettingsSelectorOption<T>> options;
  final bool showSearch;

  @override
  State<_SettingsSelectorBody<T>> createState() =>
      _SettingsSelectorBodyState<T>();
}

class _SettingsSelectorBodyState<T> extends State<_SettingsSelectorBody<T>> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final strings = AppLocalizations.of(context)!;
    final cleanQuery = _query.trim().toLowerCase();

    final filtered = cleanQuery.isEmpty
        ? widget.options
        : widget.options.where((opt) {
            final hay =
                '${opt.label} ${opt.subtitle ?? ''} ${opt.category ?? ''}'
                    .toLowerCase();
            return hay.contains(cleanQuery);
          }).toList();

    final hasCategories = filtered.any(
      (opt) => opt.category != null && opt.category!.trim().isNotEmpty,
    );

    final rows = <Widget>[];
    String? lastCategory;
    for (final opt in filtered) {
      final cat = opt.category?.trim();
      if (hasCategories && cat != null && cat.isNotEmpty && cat != lastCategory) {
        lastCategory = cat;
        rows.add(
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              cat,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        );
      }
      final isSelected = opt.value == widget.currentValue;
      rows.add(
        ListTile(
          key: ValueKey('selector_option_${opt.label}'),
          selected: isSelected,
          selectedTileColor: colors.primary.withValues(alpha: 0.10),
          leading: opt.icon != null
              ? Icon(
                  opt.icon,
                  color: isSelected ? colors.primary : colors.onSurfaceVariant,
                )
              : null,
          title: Text(
            opt.label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          subtitle: opt.subtitle != null ? Text(opt.subtitle!) : null,
          trailing: isSelected
              ? Icon(Icons.check_circle_rounded, color: colors.primary)
              : null,
          onTap: () {
            playContextSound(context, AlacenaSound.click);
            Navigator.of(context).pop(opt.value);
          },
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 10, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: strings.close,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        if (widget.showSearch)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _searchController,
              autofocus: false,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: strings.searchOptionHint,
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                suffixIcon: _query.trim().isEmpty
                    ? null
                    : IconButton(
                        tooltip: strings.close,
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        const Divider(height: 1),
        Flexible(
          child: rows.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(child: Text(strings.noResultsLabel)),
                )
              : ListView(shrinkWrap: true, children: rows),
        ),
      ],
    );
  }
}
