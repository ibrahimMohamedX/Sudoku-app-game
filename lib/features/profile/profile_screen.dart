import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../shared/theme/sudoku_palette.dart';
import '../../shared/widgets/ambient_background.dart';
import '../../shared/widgets/logo_mark.dart';
import '../../shared/widgets/pop_in.dart';
import '../game/presentation/controller/game_controller.dart';
import '../stats/progress_panel.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final controller = DevCore.locator<GameController>();
    final stars = controller.journeyStars.fold<int>(0, (t, s) => t + s);
    return Scaffold(
      backgroundColor: palette.backgroundBottom,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(context.tr('sudoku.profile')),
      ),
      body: AmbientBackground(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: <Widget>[
                  const Center(child: PopIn(child: LogoMark())),
                  const SizedBox(height: 18),
                  Text(
                    context.tr(
                      'sudoku.profile.journey',
                      args: <String, Object?>{
                        'stars': stars,
                        'dailies': controller.stats.dailyDone.length,
                      },
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: palette.textSecondary),
                  ),
                  const SizedBox(height: 18),
                  ProgressPanel(controller: controller, profile: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
