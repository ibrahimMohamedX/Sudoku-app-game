import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../shared/theme/sudoku_palette.dart';
import '../../shared/widgets/ambient_background.dart';
import '../../shared/widgets/brand_header.dart';
import '../game/presentation/controller/game_controller.dart';
import 'settings_body.dart';

/// Settings as a page of its own, with the app bar's back button to leave.
/// Same content the bottom sheet used to carry.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final controller = DevCore.locator<GameController>();
    return Scaffold(
      backgroundColor: palette.backgroundBottom,
      appBar: BrandAppBar(title: context.tr('sudoku.settings')),
      body: AmbientBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SettingsBody(controller: controller),
          ),
        ),
      ),
    );
  }
}
