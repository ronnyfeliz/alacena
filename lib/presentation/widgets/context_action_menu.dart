import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A single contextual action displayed in a long-press or right-click menu.
class ContextMenuAction {
  const ContextMenuAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.onSelected,
    this.isDestructive = false,
  });

  final String id;
  final String label;
  final IconData icon;
  final FutureOr<void> Function() onSelected;
  final bool isDestructive;
}

/// Shows a modern, compact contextual menu adapted to touch (bottom sheet) or
/// desktop pointer (anchored popup menu when [globalPosition] is provided).
Future<void> showContextActionMenu(
  BuildContext context, {
  required String title,
  String? subtitle,
  required List<ContextMenuAction> actions,
  Offset? globalPosition,
}) async {
  if (actions.isEmpty) return;

  if (globalPosition != null) {
    final overlay =
        Overlay.maybeOf(context)?.context.findRenderObject() as RenderBox?;
    if (overlay != null) {
      final selected = await showMenu<ContextMenuAction>(
        context: context,
        position: RelativeRect.fromRect(
          Rect.fromLTWH(globalPosition.dx, globalPosition.dy, 1, 1),
          Offset.zero & overlay.size,
        ),
        items: [
          for (final action in actions)
            PopupMenuItem<ContextMenuAction>(
              value: action,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    action.icon,
                    size: 20,
                    color:
                        action.isDestructive
                            ? Theme.of(context).colorScheme.error
                            : null,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    action.label,
                    style:
                        action.isDestructive
                            ? TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontWeight: FontWeight.w600,
                            )
                            : null,
                  ),
                ],
              ),
            ),
        ],
      );
      if (selected != null) {
        await selected.onSelected();
      }
      return;
    }
  }

  unawaited(HapticFeedback.mediumImpact());
  final selected = await showModalBottomSheet<ContextMenuAction>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext);
      final destructiveColor = theme.colorScheme.error;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null && subtitle.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Divider(height: 1),
              for (final action in actions)
                ListTile(
                  key: ValueKey('context_action_${action.id}'),
                  dense: true,
                  visualDensity: const VisualDensity(vertical: -0.5),
                  leading: Icon(
                    action.icon,
                    color: action.isDestructive ? destructiveColor : null,
                  ),
                  title: Text(
                    action.label,
                    style:
                        action.isDestructive
                            ? TextStyle(
                              color: destructiveColor,
                              fontWeight: FontWeight.w600,
                            )
                            : null,
                  ),
                  onTap: () => Navigator.of(sheetContext).pop(action),
                ),
            ],
          ),
        ),
      );
    },
  );

  if (selected != null) {
    await selected.onSelected();
  }
}

/// Wraps a widget to support right-click contextual menus on desktop without
/// interfering with touch taps, scrolling, or [ListTile.onLongPress].
class ContextMenuRegion extends StatelessWidget {
  const ContextMenuRegion({
    super.key,
    required this.child,
    required this.onSecondaryTap,
  });

  final Widget child;
  final void Function(Offset globalPosition) onSecondaryTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onSecondaryTapUp: (details) => onSecondaryTap(details.globalPosition),
      child: child,
    );
  }
}
