import 'package:flutter/material.dart';

import '../../navigation/navigation_ext.dart';
import 'main_icon_appbar.dart';
import '../../responsive/responsive.dart';
import '../../theme/theme.dart';

class MainAppBar extends StatelessWidget implements PreferredSizeWidget {
  const MainAppBar({
    super.key,
    this.leftWidget,
    this.centerWidget,
    this.rightWidget,
    this.title,
  });

  static const double _appBarHeight = 84;

  final String? title;
  final Widget? leftWidget;
  final Widget? centerWidget;
  final Widget? rightWidget;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        width: Responsive.width(context),
        margin: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: context.palette.surface,
          border: Border.all(color: context.palette.border),
          borderRadius: context.shape.cardRadius,
          boxShadow: context.palette.shadowLow,
        ),
        child: Row(
          spacing: 10,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            _buildLeft(context),
            _buildCenter(context),
            rightWidget ?? const SizedBox(width: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildLeft(BuildContext context) {
    if (leftWidget != null) {
      return leftWidget!;
    }

    if (context.canPopRoute) {
      return MainIconAppbar(
        onTap: () => context.popRoute<void>(),
        iconWidget: Icon(Icons.arrow_back, color: context.palette.textPrimary),
      );
    }

    return const SizedBox(width: 50);
  }

  Widget _buildCenter(BuildContext context) {
    if (centerWidget != null) {
      return centerWidget!;
    }

    final currentTitle = title;
    if (currentTitle != null) {
      return Expanded(
        child: Text(
          currentTitle,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textStyles.headlineSmall.copyWith(
            color: context.palette.textPrimary,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  @override
  Size get preferredSize => const Size.fromHeight(_appBarHeight);
}
