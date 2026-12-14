import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../shared/settings/play_mode.dart';
import '../../shared/settings/play_plan.dart';
import '../game/presentation/controller/game_controller.dart';
import 'first_run_intro.dart';
import 'language_ask.dart';
import 'mistake_limit_ask.dart';
import 'play_mode_ask.dart';
import 'play_plan_ask.dart';

/// One question of the first launch. [needs] answers "has this been settled
/// already?", so a step that was answered is never put to the player again.
class FirstRunStep {
  const FirstRunStep({required this.needs, required this.run});

  final bool Function() needs;
  final Future<void> Function(BuildContext context) run;
}

/// The questions a new player is asked, in the order he set:
///
/// 1. Language.
/// 2. How much teaching, and the three-step intro if the answer means teaching.
/// 3. How many mistakes are allowed.
/// 4. What the home screen offers: journey, free play, or both.
///
/// Every answer is stored, asked once, and changeable later in Settings. A
/// fifth question is one more entry in [steps] - nothing else changes.
abstract final class FirstRunFlow {
  static Future<void> run(BuildContext context) async {
    for (final step in steps) {
      if (!context.mounted) {
        return;
      }
      if (!step.needs()) {
        continue;
      }
      await step.run(context);
    }
  }

  static final String mistakeKey = StorageKeys.scoped(
    'sudoku',
    'mistake_chosen',
  );

  static KeyValueStore get _store => DevCore.locator<KeyValueStore>();

  static final List<FirstRunStep> steps = <FirstRunStep>[
    // 1. Language.
    FirstRunStep(
      needs: () => !_store.containsKey(StorageKeys.locale),
      run: (context) async {
        final locales = DevCore.locator<LocaleController>();
        final choice = await showLanguageAsk(context);
        await locales.setLocale(choice ?? locales.locale);
      },
    ),
    // 2. Teaching, then the intro only if that answer teaches.
    FirstRunStep(
      needs: () {
        final modes = PlayModeStore();
        if (!modes.hasChosen) {
          return true;
        }
        return modes.mode.showsIntro && !FirstRunIntro.hasSeen;
      },
      run: (context) async {
        final modes = PlayModeStore();
        if (!modes.hasChosen) {
          final mode = await showPlayModeAsk(context);
          if (!context.mounted) {
            return;
          }
          await modes.save(mode ?? modes.mode);
        }
        if (!context.mounted) {
          return;
        }
        if (modes.mode.showsIntro) {
          await FirstRunIntro.show(context);
        } else {
          await FirstRunIntro.markSeen();
        }
      },
    ),
    // 3. Mistake limit.
    FirstRunStep(
      needs: () => !_store.containsKey(mistakeKey),
      run: (context) async {
        final choice = await showMistakeLimitAsk(context);
        final controller = DevCore.locator<GameController>();
        if (choice != null) {
          await controller.updateSettings(
            controller.settings.copyWith(mistakeLimit: choice),
          );
        }
        await _store.write(mistakeKey, 'true');
      },
    ),
    // 4. What waits on the home screen.
    FirstRunStep(
      needs: () => !PlayPlanStore().hasChosen,
      run: (context) async {
        final plans = PlayPlanStore();
        final plan = await showPlayPlanAsk(context);
        if (!context.mounted) {
          return;
        }
        await plans.save(plan ?? plans.plan);
      },
    ),
  ];
}
