import 'package:flutter/material.dart';

import '../../theme/theme.dart';

class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    required this.source,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.radius = 0,
    this.semanticLabel,
    this.fallbackIcon = Icons.image_outlined,
  });

  final String source;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double radius;
  final String? semanticLabel;
  final IconData fallbackIcon;

  bool get _isNetwork =>
      source.startsWith('http://') || source.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final placeholder = Container(
      width: width,
      height: height,
      color: palette.surfaceSunken,
      alignment: Alignment.center,
      child: Icon(fallbackIcon, color: palette.textTertiary),
    );
    Widget error(BuildContext context, Object error, StackTrace? stackTrace) {
      return placeholder;
    }

    Widget frame(
      BuildContext context,
      Widget child,
      int? frame,
      bool wasSynchronouslyLoaded,
    ) {
      if (wasSynchronouslyLoaded) {
        return child;
      }
      return AnimatedOpacity(
        opacity: frame == null ? 0 : 1,
        duration: AppMotion.scaled(context, AppDurations.normal),
        curve: AppCurves.enter,
        child: child,
      );
    }

    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    final cacheWidth = width != null && width!.isFinite
        ? (width! * pixelRatio).round()
        : null;
    final image = _isNetwork
        ? Image.network(
            source,
            width: width,
            height: height,
            cacheWidth: cacheWidth,
            fit: fit,
            semanticLabel: semanticLabel,
            errorBuilder: error,
            frameBuilder: frame,
          )
        : Image.asset(
            source,
            width: width,
            height: height,
            cacheWidth: cacheWidth,
            fit: fit,
            semanticLabel: semanticLabel,
            errorBuilder: error,
            frameBuilder: frame,
          );
    if (radius <= 0) {
      return image;
    }
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: image);
  }
}
