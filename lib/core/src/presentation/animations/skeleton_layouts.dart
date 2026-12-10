import 'package:flutter/material.dart';

import '../../theme/app_shape.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import 'skeleton.dart';

class SkeletonText extends StatelessWidget {
  const SkeletonText({
    super.key,
    this.lines = 3,
    this.lineHeight = 14,
    this.lastLineFactor = 0.6,
    this.spacing = AppSpacing.sm,
  });

  final int lines;
  final double lineHeight;
  final double lastLineFactor;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return SkeletonShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (var index = 0; index < lines; index++) ...<Widget>[
            if (index > 0) SizedBox(height: spacing),
            index == lines - 1 && lines > 1
                ? FractionallySizedBox(
                    widthFactor: lastLineFactor,
                    child: SkeletonBox(height: lineHeight),
                  )
                : SkeletonBox(height: lineHeight),
          ],
        ],
      ),
    );
  }
}

class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key, this.height = 140, this.showAvatar = false});

  final double height;
  final bool showAvatar;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SkeletonShimmer(
      child: Container(
        height: height,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: context.shape.cardRadius,
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                if (showAvatar) ...<Widget>[
                  const SkeletonBox(height: 40, circle: true),
                  const SizedBox(width: AppSpacing.md),
                ],
                const Expanded(child: SkeletonBox(height: 16)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const SkeletonBox(height: 12),
            const SizedBox(height: AppSpacing.sm),
            const FractionallySizedBox(
              widthFactor: 0.7,
              child: SkeletonBox(height: 12),
            ),
            const Spacer(),
            FractionallySizedBox(
              widthFactor: 0.35,
              child: SkeletonBox(height: 28, radius: context.shape.pill),
            ),
          ],
        ),
      ),
    );
  }
}

class SkeletonGrid extends StatelessWidget {
  const SkeletonGrid({
    super.key,
    this.itemCount = 6,
    this.minItemWidth = 240,
    this.itemHeight = 140,
    this.spacing = AppSpacing.lg,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
  });

  final int itemCount;
  final double minItemWidth;
  final double itemHeight;
  final double spacing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final available = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : minItemWidth;
          final raw = ((available + spacing) / (minItemWidth + spacing))
              .floor();
          final columns = raw < 1 ? 1 : raw;
          final width = (available - spacing * (columns - 1)) / columns;
          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: <Widget>[
              for (var index = 0; index < itemCount; index++)
                SizedBox(
                  width: width,
                  child: SkeletonCard(height: itemHeight),
                ),
            ],
          );
        },
      ),
    );
  }
}
