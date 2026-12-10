import 'package:flutter/material.dart';

import '../../navigation/navigation_ext.dart';
import '../../theme/theme.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    this.title,
    this.titleWidget,
    this.leading,
    this.actions = const <Widget>[],
    this.bottom,
    this.centerTitle,
    this.showBack = true,
    this.transparent = false,
  });

  final String? title;
  final Widget? titleWidget;
  final Widget? leading;
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;
  final bool? centerTitle;
  final bool showBack;
  final bool transparent;

  @override
  Size get preferredSize {
    return Size.fromHeight(
      kToolbarHeight + (bottom?.preferredSize.height ?? 0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final canBack = showBack && context.canPopRoute;
    final Widget? lead =
        leading ??
        (canBack
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => context.popRoute<void>(),
              )
            : null);
    return AppBar(
      automaticallyImplyLeading: false,
      leading: lead,
      centerTitle: centerTitle,
      backgroundColor: transparent ? Colors.transparent : palette.surface,
      title: titleWidget ?? (title == null ? null : Text(title!)),
      actions: <Widget>[
        ...actions,
        const SizedBox(width: AppSpacing.xs),
      ],
      bottom: bottom,
      shape: transparent
          ? null
          : Border(bottom: BorderSide(color: palette.border)),
    );
  }
}
