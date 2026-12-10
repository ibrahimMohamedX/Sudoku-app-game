import 'package:flutter/widgets.dart';

abstract final class AppSpacing {
  static const double xxxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  static const EdgeInsets page = EdgeInsets.symmetric(horizontal: 20);

  static const EdgeInsets pageSmall = EdgeInsets.symmetric(horizontal: 10);

  static const EdgeInsets allXxs = EdgeInsets.all(2);

  static const EdgeInsets allXs = EdgeInsets.all(4);

  static const EdgeInsets allSm = EdgeInsets.all(8);

  static const EdgeInsets allMd = EdgeInsets.all(12);

  static const EdgeInsets allLg = EdgeInsets.all(16);

  static const EdgeInsets verticalSm = EdgeInsets.symmetric(vertical: 8);

  static const EdgeInsets verticalMd = EdgeInsets.symmetric(vertical: 10);

  static const EdgeInsets button = EdgeInsets.symmetric(
    horizontal: 15,
    vertical: 5,
  );

  static const EdgeInsets buttonSmall = EdgeInsets.symmetric(
    horizontal: 8,
    vertical: 3,
  );

  static const SizedBox gapXs = SizedBox(width: xs, height: xs);

  static const SizedBox gapSm = SizedBox(width: sm, height: sm);

  static const SizedBox gapMd = SizedBox(width: md, height: md);

  static const SizedBox gapLg = SizedBox(width: lg, height: lg);

  static const SizedBox gapXl = SizedBox(width: xl, height: xl);
}
