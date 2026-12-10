import 'package:flutter/widgets.dart';
import 'package:sudoku/core/core.dart';

import '../../domain/session/hint_info.dart';

class HintText {
  const HintText({required this.title, required this.body, this.extra});

  final String title;
  final String body;
  final String? extra;
}

abstract final class HintTextBuilder {
  static HintText build(BuildContext context, HintInfo hint) {
    final technique = hint.technique;
    if (technique == null) {
      return HintText(
        title: context.tr('sudoku.hint.title'),
        body: context.tr('sudoku.hint.fallback', args: _args(context, hint)),
      );
    }
    final needs = hint.preTechniques.isEmpty
        ? null
        : context.tr(
            'sudoku.hint.needs',
            args: <String, Object?>{
              'techniques': hint.preTechniques
                  .map((item) => context.tr('sudoku.tech.${item.name}'))
                  .join(', '),
            },
          );
    return HintText(
      title: context.tr('sudoku.tech.${technique.name}'),
      body: context.tr(
        'sudoku.hint.${technique.name}',
        args: _args(context, hint),
      ),
      extra: needs,
    );
  }

  static Map<String, Object?> _args(BuildContext context, HintInfo hint) {
    return <String, Object?>{
      'digit': hint.digit,
      'unit': unitName(context, hint.unitIndex),
    };
  }

  static String unitName(BuildContext context, int unitIndex) {
    if (unitIndex < 0) {
      return '';
    }
    if (unitIndex < 9) {
      return context.tr(
        'sudoku.unit.row',
        args: <String, Object?>{'n': unitIndex + 1},
      );
    }
    if (unitIndex < 18) {
      return context.tr(
        'sudoku.unit.col',
        args: <String, Object?>{'n': unitIndex - 8},
      );
    }
    return context.tr(
      'sudoku.unit.box',
      args: <String, Object?>{'n': unitIndex - 17},
    );
  }
}
