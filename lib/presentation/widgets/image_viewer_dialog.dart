import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';

enum ImageViewerSourceType { asset, file, network }

/// Describes an image source that can be rendered inside [showZoomableImageViewer].
class ImageViewerSource {
  const ImageViewerSource._({
    required this.type,
    required this.location,
    this.fallbackAsset,
  });

  const ImageViewerSource.asset(String assetPath)
    : this._(type: ImageViewerSourceType.asset, location: assetPath);

  const ImageViewerSource.file(String filePath, {String? fallbackAsset})
    : this._(
        type: ImageViewerSourceType.file,
        location: filePath,
        fallbackAsset: fallbackAsset,
      );

  const ImageViewerSource.network(String url)
    : this._(type: ImageViewerSourceType.network, location: url);

  final ImageViewerSourceType type;
  final String location;
  final String? fallbackAsset;
}

/// Resolves a local image path synchronously if it is absolute and exists.
File? resolveLocalImageFileSync(String? path) {
  if (path == null || path.trim().isEmpty) return null;
  final file = File(path);
  if (file.isAbsolute && file.existsSync()) return file;
  return null;
}

/// Resolves either an absolute file path or a path relative to the app
/// documents directory (such as `recipe_photos/<uuid>.jpg`).
Future<File?> resolveLocalImageFile(String? path) async {
  if (path == null || path.trim().isEmpty) return null;
  final direct = File(path);
  if (direct.existsSync()) return direct;
  if (p.isAbsolute(path)) return null;
  try {
    final directory = await getApplicationDocumentsDirectory();
    final resolved = File(p.join(directory.path, path));
    return resolved.existsSync() ? resolved : null;
  } catch (_) {
    return null;
  }
}

/// Returns a displayable [ImageViewerSource] for [dish], or `null` if none exists.
ImageViewerSource? resolveDishImageSource(Dish dish) {
  final photoPath = dish.photoPath?.trim();
  final asset = dish.image?.trim();
  if (photoPath != null && photoPath.isNotEmpty) {
    return ImageViewerSource.file(
      photoPath,
      fallbackAsset: (asset != null && asset.isNotEmpty) ? asset : null,
    );
  }
  if (asset != null && asset.isNotEmpty) {
    return ImageViewerSource.asset(asset);
  }
  return null;
}

/// Returns a displayable [ImageViewerSource] for a pantry or shopping item,
/// or `null` if neither a local photo file nor a catalog asset is available.
ImageViewerSource? resolveItemImageSource({
  String? photoPath,
  String? imageAsset,
}) {
  final cleanPhoto = photoPath?.trim();
  if (cleanPhoto != null && cleanPhoto.isNotEmpty) {
    final file = File(cleanPhoto);
    if (file.existsSync()) {
      return ImageViewerSource.file(
        cleanPhoto,
        fallbackAsset: (imageAsset != null && imageAsset.trim().isNotEmpty)
            ? imageAsset.trim()
            : null,
      );
    }
  }
  final cleanAsset = imageAsset?.trim();
  if (cleanAsset != null && cleanAsset.isNotEmpty) {
    return ImageViewerSource.asset(cleanAsset);
  }
  return null;
}

/// Opens a centralized modal dialog displaying [source] with pinch/drag zoom,
/// double-tap zoom toggle, and back-button / close-button dismissal.
Future<void> showZoomableImageViewer(
  BuildContext context, {
  required ImageViewerSource source,
  String? title,
}) {
  final strings = AppLocalizations.of(context)!;
  return showGeneralDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: strings.close,
    barrierColor: Colors.black.withValues(alpha: 0.88),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogContext, animation, secondaryAnimation) =>
        _ZoomableImageViewerDialog(source: source, title: title),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _ZoomableImageViewerDialog extends StatefulWidget {
  const _ZoomableImageViewerDialog({required this.source, this.title});

  final ImageViewerSource source;
  final String? title;

  @override
  State<_ZoomableImageViewerDialog> createState() =>
      _ZoomableImageViewerDialogState();
}

class _ZoomableImageViewerDialogState
    extends State<_ZoomableImageViewerDialog> {
  final _transformationController = TransformationController();
  Offset? _doubleTapPosition;
  Future<File?>? _resolvedFileFuture;

  @override
  void initState() {
    super.initState();
    _transformationController.addListener(_onTransformChanged);
    if (widget.source.type == ImageViewerSourceType.file &&
        resolveLocalImageFileSync(widget.source.location) == null) {
      _resolvedFileFuture = resolveLocalImageFile(widget.source.location);
    }
  }

  @override
  void dispose() {
    _transformationController.removeListener(_onTransformChanged);
    _transformationController.dispose();
    super.dispose();
  }

  void _onTransformChanged() {
    if (mounted) setState(() {});
  }

  double get _currentScale => _transformationController.value.getMaxScaleOnAxis();

  bool get _isZoomed => _currentScale > 1.05;

  void _resetZoom() {
    _transformationController.value = Matrix4.identity();
  }

  void _toggleDoubleTapZoom() {
    if (_isZoomed) {
      _resetZoom();
      return;
    }
    const targetScale = 2.5;
    final position = _doubleTapPosition ?? Offset.zero;
    final matrix = Matrix4.identity()
      ..translateByDouble(
        -position.dx * (targetScale - 1),
        -position.dy * (targetScale - 1),
        0,
        1,
      )
      ..scaleByDouble(targetScale, targetScale, 1, 1);
    _transformationController.value = matrix;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 720;
    final horizontalPadding = isWide ? 48.0 : 16.0;
    final verticalPadding = isWide ? 36.0 : 16.0;

    void closeDialog() {
      Navigator.of(context, rootNavigator: true).pop();
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): closeDialog,
      },
      child: Focus(
        autofocus: true,
        child: Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  key: const ValueKey('image_viewer_backdrop'),
                  behavior: HitTestBehavior.opaque,
                  onTap: closeDialog,
                  child: const SizedBox.expand(),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: verticalPadding,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 960,
                        maxHeight: 820,
                      ),
                      child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFF14110F),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      GestureDetector(
                        onDoubleTapDown: (details) =>
                            _doubleTapPosition = details.localPosition,
                        onDoubleTap: _toggleDoubleTapZoom,
                        child: InteractiveViewer(
                          transformationController: _transformationController,
                          minScale: 1.0,
                          maxScale: 5.0,
                          panEnabled: true,
                          scaleEnabled: true,
                          boundaryMargin: const EdgeInsets.all(24),
                          child: Center(
                            child: _buildImageContent(strings),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 10,
                        left: 14,
                        right: 10,
                        child: Row(
                          children: [
                            Expanded(
                              child: widget.title != null &&
                                      widget.title!.trim().isNotEmpty
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.56,
                                        ),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        widget.title!.trim(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(color: Colors.white),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filledTonal(
                              tooltip: strings.close,
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black.withValues(
                                  alpha: 0.65,
                                ),
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () =>
                                  Navigator.of(context, rootNavigator: true)
                                      .pop(),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                      ),
                      if (_isZoomed)
                        Positioned(
                          bottom: 14,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.black.withValues(
                                  alpha: 0.7,
                                ),
                                foregroundColor: Colors.white,
                              ),
                              onPressed: _resetZoom,
                              icon: const Icon(Icons.zoom_out_map, size: 18),
                              label: Text(strings.zoomReset),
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
      ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageContent(AppLocalizations strings) {
    switch (widget.source.type) {
      case ImageViewerSourceType.asset:
        return Image.asset(
          widget.source.location,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stack) => _errorState(strings),
        );
      case ImageViewerSourceType.network:
        return Image.network(
          widget.source.location,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, progress) => progress == null
              ? child
              : const Center(child: CircularProgressIndicator()),
          errorBuilder: (context, error, stack) => _errorState(strings),
        );
      case ImageViewerSourceType.file:
        final syncFile = resolveLocalImageFileSync(widget.source.location);
        if (syncFile != null) {
          return Image.file(
            syncFile,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stack) => _fileFallback(strings),
          );
        }
        return FutureBuilder<File?>(
          future: _resolvedFileFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final file = snapshot.data;
            if (file == null || !file.existsSync()) {
              return _fileFallback(strings);
            }
            return Image.file(
              file,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stack) => _fileFallback(strings),
            );
          },
        );
    }
  }

  Widget _fileFallback(AppLocalizations strings) {
    final fallbackAsset = widget.source.fallbackAsset;
    if (fallbackAsset != null && fallbackAsset.isNotEmpty) {
      return Image.asset(
        fallbackAsset,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stack) => _errorState(strings),
      );
    }
    return _errorState(strings);
  }

  Widget _errorState(AppLocalizations strings) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.broken_image_outlined,
          size: 56,
          color: Colors.white70,
        ),
        const SizedBox(height: 12),
        Text(
          strings.imageLoadFailed,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70),
        ),
      ],
    ),
  );
}
