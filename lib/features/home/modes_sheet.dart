import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../game/domain/stats/modes.dart';
import '../game/presentation/controller/game_controller.dart';

Future<void> showModesSheet(
  BuildContext context,
  GameController controller,
) async {
  const icons = <IconData>[
    Icons.timer_rounded,
    Icons.gpp_good_rounded,
    Icons.favorite_rounded,
  ];
  final mode = await showModalBottomSheet<GameMode>(
    context: context,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (final mode in GameMode.values)
            ListTile(
              leading: Icon(icons[mode.index]),
              title: Text(sheet.tr('sudoku.mode.${mode.name}')),
              subtitle: Text(sheet.tr('sudoku.mode.${mode.name}.info')),
              onTap: () => Navigator.of(sheet).pop(mode),
            ),
        ],
      ),
    ),
  );
  if (mode == null || controller.isGenerating) {
    return;
  }
  if (await controller.startMode(mode) && context.mounted) {
    await context.pushRoute<void>('/game');
  }
}
