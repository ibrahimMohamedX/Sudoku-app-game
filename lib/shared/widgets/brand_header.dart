import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../theme/brand.dart';
import 'press_scale.dart';

/// One header for every screen: the icon's gradient, white type, a soft lip of
/// depth. Screens stop inventing their own bar.
class BrandBar extends StatelessWidget {
  const BrandBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        gradient: Brand.sweep,
        borderRadius: BorderRadius.circular(BrandShape.rLg),
        boxShadow: Brand.depth(),
      ),
      child: Row(
        children: <Widget>[
          if (onBack != null)
            PressScale(
              onTap: onBack,
              semanticLabel: context.tr('app.back'),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(BrandShape.rSm),
                ),
                child: Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.arrow_forward_rounded
                      : Icons.arrow_back_rounded,
                  size: 20,
                  color: Colors.white,
                ),
              ),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
                color: Colors.white,
                shadows: <Shadow>[
                  Shadow(
                    color: Brand.navy.withValues(alpha: 0.25),
                    offset: const Offset(0, 1),
                    blurRadius: 2,
                  ),
                ],
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// The same bar as a Scaffold app bar.
class BrandAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BrandAppBar({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Size get preferredSize => const Size.fromHeight(76);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        12,
        MediaQuery.paddingOf(context).top + 8,
        12,
        12,
      ),
      decoration: BoxDecoration(
        gradient: Brand.sweep,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(BrandShape.rLg),
          bottomRight: Radius.circular(BrandShape.rLg),
        ),
        boxShadow: Brand.depth(),
      ),
      child: Row(
        children: <Widget>[
          PressScale(
            onTap: () => context.popRoute(),
            semanticLabel: context.tr('app.back'),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(BrandShape.rSm),
              ),
              child: Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.arrow_forward_rounded
                    : Icons.arrow_back_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                shadows: <Shadow>[
                  Shadow(
                    color: Brand.navy.withValues(alpha: 0.25),
                    offset: const Offset(0, 1),
                    blurRadius: 2,
                  ),
                ],
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
