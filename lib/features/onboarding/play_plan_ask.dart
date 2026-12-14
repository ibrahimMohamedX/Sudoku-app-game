import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../shared/settings/play_plan.dart';
import '../../shared/theme/brand.dart';
import '../../shared/theme/sudoku_palette.dart';
import '../../shared/widgets/pill_button.dart';
import 'play_mode_ask.dart' show PressableCard;

/// The second first-launch question: what should the home screen offer? Asked
/// once, after the teaching question and its intro, and changeable in Settings.
Future<PlayPlan?> showPlayPlanAsk(BuildContext context) {
  return showDialog<PlayPlan>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => const PlayPlanAsk(),
  );
}

class PlayPlanAsk extends StatefulWidget {
  const PlayPlanAsk({super.key});

  @override
  State<PlayPlanAsk> createState() => _PlayPlanAskState();
}

class _PlayPlanAskState extends State<PlayPlanAsk> {
  PlayPlan _choice = PlayPlan.both;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(BrandShape.rLg),
            border: Border.all(color: Brand.hairlineFor(palette.isDark)),
            boxShadow: Brand.depth(),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                context.tr('sudoku.plan.title'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.tr('sudoku.plan.sub'),
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              for (final plan in PlayPlan.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: PressableCard(
                    onTap: () => setState(() => _choice = plan),
                    selected: _choice == plan,
                    palette: palette,
                    child: Row(
                      children: <Widget>[
                        Icon(
                          _choice == plan
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          size: 22,
                          color: _choice == plan
                              ? palette.accent
                              : palette.textSecondary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                context.tr(plan.labelKey),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: palette.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.tr(plan.bodyKey),
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.35,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 6),
              PillButton(
                label: context.tr('sudoku.play.continue'),
                expand: true,
                onTap: () => Navigator.of(context).pop(_choice),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks before the journey opens, for players who chose free play.
Future<bool> showJourneyUnlockAsk(BuildContext context) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final palette = SudokuPalette.of(dialogContext);
      return AlertDialog(
        backgroundColor: palette.surface,
        title: Text(
          dialogContext.tr('sudoku.plan.locked.title'),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
        ),
        content: Text(
          dialogContext.tr('sudoku.plan.locked.body'),
          style: TextStyle(
            fontSize: 13.5,
            height: 1.45,
            color: palette.textSecondary,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(dialogContext.tr('sudoku.plan.locked.cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(dialogContext.tr('sudoku.plan.locked.start')),
          ),
        ],
      );
    },
  );
  return answer ?? false;
}
