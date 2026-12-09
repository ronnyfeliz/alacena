import 'package:flutter/material.dart';

/// Canonical asset path for the Innovatech brand icon used across the app.
const String kInnovatechIconAsset = 'assets/branding/innovatech_icon.png';

/// Renders the Innovatech brand icon with consistent proportions, crisp
/// scaling, and reliable light/dark-mode contrast without destructive tinting.
class InnovatechIcon extends StatelessWidget {
  const InnovatechIcon({
    super.key,
    this.size = 24,
    this.semanticLabel,
  });

  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final cacheExtent = (size * 3).round().clamp(48, 512);
    final image = Image.asset(
      kInnovatechIconAsset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      cacheWidth: cacheExtent,
      cacheHeight: cacheExtent,
      semanticLabel: semanticLabel,
    );

    return SizedBox(width: size, height: size, child: image);
  }
}
