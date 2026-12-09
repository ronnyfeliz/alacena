import 'dart:async';

import 'package:flutter/material.dart';

/// Semantic type for floating toast notifications.
enum AppToastType {
  /// Green confirmation for successful actions (saved, added, marked bought).
  success,

  /// Innovatech blue informational notice (settings sync, reminders, previews).
  info,

  /// Red confirmation for intentional deletions (removed from list/pantry).
  deleted,

  /// Darker red with warning border & icon for action failures.
  error,
}

/// Centralized, non-blocking floating toast notification system.
///
/// Renders a compact, modern rectangular banner at the bottom of the screen
/// using the root [Overlay], without shifting layout or blocking user input.
/// Prevents duplicate overlays when simultaneous actions fire and cleans up
/// its auto-dismiss timer automatically if the widget tree is disposed.
class AppToast {
  AppToast._();

  static OverlayEntry? _activeEntry;
  static _AppToastBannerState? _activeBannerState;
  static String? _activeMessage;
  static AppToastType? _activeType;
  static DateTime? _activeShownAt;

  /// Shows a floating toast at the bottom of the screen.
  ///
  /// Automatically disappears after [duration] (default 1.7s).
  static void show(
    BuildContext context, {
    required String message,
    AppToastType type = AppToastType.success,
    Duration duration = const Duration(milliseconds: 1700),
  }) {
    final trimmed = message.trim();
    if (trimmed.isEmpty) return;

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null || !overlay.mounted) return;

    final now = DateTime.now();
    final isSameActive =
        _activeEntry != null &&
        _activeMessage == trimmed &&
        _activeType == type &&
        _activeShownAt != null &&
        now.difference(_activeShownAt!) < const Duration(milliseconds: 2500);

    if (isSameActive) {
      _activeBannerState?.resetTimer(duration);
      return;
    }

    dismiss();

    _activeMessage = trimmed;
    _activeType = type;
    _activeShownAt = now;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) {
        final media = MediaQuery.of(overlayContext);
        final bottomInset =
            media.viewInsets.bottom > 0
                ? media.viewInsets.bottom + 16
                : media.viewPadding.bottom + 84;
        return Positioned(
          left: 16,
          right: 16,
          bottom: bottomInset,
          child: IgnorePointer(
            ignoring: true,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: _AppToastBanner(
                  key: const ValueKey('app_toast_banner'),
                  message: trimmed,
                  type: type,
                  duration: duration,
                  onStateReady: (state) => _activeBannerState = state,
                  onFinished: () {
                    if (_activeEntry == entry) {
                      dismiss();
                    }
                  },
                ),
              ),
            ),
          ),
        );
      },
    );

    _activeEntry = entry;
    overlay.insert(entry);
  }

  /// Immediately removes any visible toast and cancels pending timers.
  static void dismiss() {
    _activeBannerState?.cancelTimer();
    _activeBannerState = null;
    _activeMessage = null;
    _activeType = null;
    _activeShownAt = null;
    final entry = _activeEntry;
    _activeEntry = null;
    if (entry != null) {
      try {
        entry.remove();
      } catch (_) {}
    }
  }
}

class _AppToastBanner extends StatefulWidget {
  const _AppToastBanner({
    super.key,
    required this.message,
    required this.type,
    required this.duration,
    required this.onStateReady,
    required this.onFinished,
  });

  final String message;
  final AppToastType type;
  final Duration duration;
  final ValueChanged<_AppToastBannerState> onStateReady;
  final VoidCallback onFinished;

  @override
  State<_AppToastBanner> createState() => _AppToastBannerState();
}

class _AppToastBannerState extends State<_AppToastBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  Timer? _dismissTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      reverseDuration: const Duration(milliseconds: 160),
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    widget.onStateReady(this);
    unawaited(_controller.forward());
    resetTimer(widget.duration);
  }

  void resetTimer(Duration duration) {
    _dismissTimer?.cancel();
    _dismissTimer = Timer(duration, () {
      if (!mounted) return;
      unawaited(
        _controller.reverse().whenComplete(() {
          if (mounted) {
            widget.onFinished();
          }
        }),
      );
    });
  }

  void cancelTimer() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
  }

  @override
  void dispose() {
    cancelTimer();
    if (AppToast._activeBannerState == this) {
      AppToast._activeBannerState = null;
      AppToast._activeEntry = null;
      AppToast._activeMessage = null;
      AppToast._activeType = null;
      AppToast._activeShownAt = null;
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (
      Color bg,
      Color? border,
      Color iconColor,
      IconData icon,
    ) = switch (widget.type) {
      AppToastType.success => (
        const Color(0xFF236E44),
        const Color(0xFF81E6B2),
        Colors.white,
        Icons.check_circle_rounded,
      ),
      AppToastType.info => (
        const Color(0xFF0A4B78),
        const Color(0xFF90CAF9),
        Colors.white,
        Icons.info_outline_rounded,
      ),
      AppToastType.deleted => (
        const Color(0xFFC62828),
        null,
        Colors.white,
        Icons.delete_outline_rounded,
      ),
      AppToastType.error => (
        const Color(0xFF8E1B1B),
        const Color(0xFFFFCDD2),
        Colors.white,
        Icons.error_outline_rounded,
      ),
    };

    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: Semantics(
          liveRegion: true,
          label: widget.message,
          child: Material(
            color: Colors.transparent,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(14),
                border:
                    border != null ? Border.all(color: border, width: 1.2) : null,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x44000000),
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: iconColor, size: 19),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        widget.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
