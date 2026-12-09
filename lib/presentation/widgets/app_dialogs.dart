import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/audio/sound_effects.dart';
import '../providers/app_providers.dart';

/// Semantic variants for Innovatech's unified confirmation and notice dialogs.
enum AppDialogVariant { success, info, warning, error, destructive }

class _VariantStyle {
  const _VariantStyle({
    required this.accent,
    required this.foregroundOnAccent,
    required this.defaultIcon,
    required this.defaultConfirmIcon,
  });

  final Color accent;
  final Color foregroundOnAccent;
  final IconData defaultIcon;
  final IconData defaultConfirmIcon;
}

_VariantStyle _resolveVariantStyle(
  ThemeData theme,
  AppDialogVariant variant,
) {
  final scheme = theme.colorScheme;
  final isDark = theme.brightness == Brightness.dark;
  return switch (variant) {
    AppDialogVariant.success => _VariantStyle(
      accent: isDark ? const Color(0xFF4CAF7D) : AppTheme.avocado,
      foregroundOnAccent: Colors.white,
      defaultIcon: Icons.check_circle_outline_rounded,
      defaultConfirmIcon: Icons.check_rounded,
    ),
    AppDialogVariant.info => _VariantStyle(
      accent: AppTheme.innovatechBlue,
      foregroundOnAccent: Colors.white,
      defaultIcon: Icons.info_outline_rounded,
      defaultConfirmIcon: Icons.check_rounded,
    ),
    AppDialogVariant.warning => _VariantStyle(
      accent: isDark ? AppTheme.mango : const Color(0xFFC27200),
      foregroundOnAccent: isDark ? AppTheme.coffee : Colors.white,
      defaultIcon: Icons.warning_amber_rounded,
      defaultConfirmIcon: Icons.check_rounded,
    ),
    AppDialogVariant.error => _VariantStyle(
      accent: scheme.error,
      foregroundOnAccent: scheme.onError,
      defaultIcon: Icons.error_outline_rounded,
      defaultConfirmIcon: Icons.close_rounded,
    ),
    AppDialogVariant.destructive => _VariantStyle(
      accent: scheme.error,
      foregroundOnAccent: scheme.onError,
      defaultIcon: Icons.delete_outline_rounded,
      defaultConfirmIcon: Icons.delete_outline_rounded,
    ),
  };
}

/// Standardized dialog shape and visual decoration shared by custom form dialogs
/// and centralized confirm/notice dialogs across Alacena / Innovatech.
ShapeBorder appDialogShape(ThemeData theme, {Color? accentBorder}) =>
    RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: BorderSide(
        color:
            accentBorder ??
            theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
      ),
    );

/// Displays a standardized, responsive confirmation dialog.
///
/// Always returns `false` when dismissed without explicit confirmation, so
/// tapping outside or pressing Back never executes an unintended action.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String cancelLabel,
  required String confirmLabel,
  AppDialogVariant variant = AppDialogVariant.info,
  IconData? icon,
  IconData? confirmIcon,
  IconData cancelIcon = Icons.close_rounded,
  String? highlightText,
  bool? barrierDismissible,
}) async {
  playContextSound(context, AlacenaSound.popup);
  final canDismissOutside =
      barrierDismissible ??
      (variant != AppDialogVariant.destructive &&
          variant != AppDialogVariant.warning);
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: canDismissOutside,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final style = _resolveVariantStyle(theme, variant);
      final effectiveIcon = icon ?? style.defaultIcon;
      final effectiveConfirmIcon = confirmIcon ?? style.defaultConfirmIcon;

      return AlertDialog(
        shape: appDialogShape(
          theme,
          accentBorder: style.accent.withValues(alpha: 0.35),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        icon: Center(
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: style.accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: style.accent.withValues(alpha: 0.32),
              ),
            ),
            child: Icon(effectiveIcon, color: style.accent, size: 28),
          ),
        ),
        title: Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.45,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (highlightText != null &&
                    highlightText.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: style.accent.withValues(alpha: 0.11),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: style.accent.withValues(alpha: 0.30),
                      ),
                    ),
                    child: Text(
                      highlightText,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: style.accent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actionsAlignment: MainAxisAlignment.end,
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            icon: Icon(cancelIcon, size: 18),
            label: Text(cancelLabel),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: style.accent,
              foregroundColor: style.foregroundOnAccent,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            icon: Icon(effectiveConfirmIcon, size: 18),
            label: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return result == true;
}

/// Displays a standardized single-action informational, success, warning, or
/// error dialog.
Future<void> showAppNoticeDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String dismissLabel,
  AppDialogVariant variant = AppDialogVariant.info,
  IconData? icon,
  IconData dismissIcon = Icons.check_rounded,
  String? highlightText,
}) async {
  playContextSound(context, AlacenaSound.popup);
  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final style = _resolveVariantStyle(theme, variant);
      return AlertDialog(
        shape: appDialogShape(
          theme,
          accentBorder: style.accent.withValues(alpha: 0.35),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        icon: Center(
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: style.accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: style.accent.withValues(alpha: 0.32),
              ),
            ),
            child: Icon(
              icon ?? style.defaultIcon,
              color: style.accent,
              size: 28,
            ),
          ),
        ),
        title: Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.45,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (highlightText != null &&
                    highlightText.trim().isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: style.accent.withValues(alpha: 0.11),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: style.accent.withValues(alpha: 0.30),
                      ),
                    ),
                    child: Text(
                      highlightText,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: style.accent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actionsAlignment: MainAxisAlignment.end,
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actions: [
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: style.accent,
              foregroundColor: style.foregroundOnAccent,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(),
            icon: Icon(dismissIcon, size: 18),
            label: Text(dismissLabel),
          ),
        ],
      );
    },
  );
}
