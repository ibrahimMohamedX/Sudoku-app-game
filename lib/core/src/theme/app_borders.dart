import 'package:flutter/widgets.dart';

import 'app_colors.dart';

abstract final class AppBorders {
  static final Border primary = Border.all(width: 2, color: AppColors.primary);

  static final Border primaryBold = Border.all(
    width: 3,
    color: AppColors.primary,
  );

  static final Border accent = Border.all(width: 1, color: AppColors.accent);

  static final Border accentBold = Border.all(
    width: 2,
    color: AppColors.accent,
  );

  static final Border success = Border.all(
    width: 2,
    color: AppColors.successLight,
  );

  static final Border danger = Border.all(
    width: 2,
    color: AppColors.dangerDark,
  );

  static final Border hover = Border.all(
    width: 2,
    color: AppColors.hoverStrong,
  );

  static Border custom({required Color color, double width = 1}) {
    return Border.all(width: width, color: color);
  }
}
