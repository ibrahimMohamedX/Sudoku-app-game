import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../shared/theme/brand.dart';
import '../../shared/theme/sudoku_palette.dart';
import '../../shared/widgets/pill_button.dart';

/// The first thing a new player sees: three steps that explain the rules, the
/// notes, and the hint button. Shown once, on the first launch, and then only
/// from Settings ("How to play").
class FirstRunIntro extends StatefulWidget {
  const FirstRunIntro({super.key, required this.onDone});

  final VoidCallback onDone;

  static final String seenKey = StorageKeys.scoped('sudoku', 'intro_seen');

  static bool get hasSeen => DevCore.locator<KeyValueStore>().readString(
    seenKey,
  ) == 'true';

  static Future<void> markSeen() async {
    await DevCore.locator<KeyValueStore>().write(seenKey, 'true');
  }

  /// Shows the intro on the first launch only, unless [force] is set.
  static Future<void> show(BuildContext context, {bool force = false}) async {
    if (!force && hasSeen) {
      return;
    }
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (dialogContext) => FirstRunIntro(
        onDone: () {
          Navigator.of(dialogContext).pop();
        },
      ),
    );
    await markSeen();
  }

  @override
  State<FirstRunIntro> createState() => _FirstRunIntroState();
}

class _FirstRunIntroState extends State<FirstRunIntro> {
  final PageController _pages = PageController();
  int _index = 0;

  static const List<(IconData, String, String, String)> _steps =
      <(IconData, String, String, String)>[
        (
          Icons.grid_view_rounded,
          'sudoku.intro.1.title',
          'sudoku.intro.1.body',
          'sudoku.intro.1.art',
        ),
        (
          Icons.edit_rounded,
          'sudoku.intro.2.title',
          'sudoku.intro.2.body',
          'sudoku.intro.2.art',
        ),
        (
          Icons.lightbulb_rounded,
          'sudoku.intro.3.title',
          'sudoku.intro.3.body',
          'sudoku.intro.3.art',
        ),
      ];

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == _steps.length - 1) {
      widget.onDone();
      return;
    }
    _pages.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final last = _index == _steps.length - 1;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(BrandShape.rLg),
            border: Border.all(color: Brand.hairlineFor(palette.isDark)),
            boxShadow: Brand.depth(),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: widget.onDone,
                  child: Text(
                    context.tr('sudoku.intro.skip'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 300,
                child: PageView.builder(
                  controller: _pages,
                  itemCount: _steps.length,
                  onPageChanged: (value) => setState(() => _index = value),
                  itemBuilder: (context, index) {
                    final (icon, title, body, art) = _steps[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        _Art(icon: icon, caption: context.tr(art)),
                        const SizedBox(height: 22),
                        Text(
                          context.tr(title),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.tr(body),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (var i = 0; i < _steps.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _index ? 22 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: i == _index
                            ? palette.accent
                            : palette.gridLine,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              PillButton(
                label: context.tr(
                  last ? 'sudoku.intro.start' : 'sudoku.intro.next',
                ),
                expand: true,
                onTap: _next,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small piece of the game itself as the illustration: a mini board with a
/// few digits, a mini keypad showing notes, and the hint bulb.
class _Art extends StatelessWidget {
  const _Art({required this.icon, required this.caption});

  final IconData icon;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return Column(
      children: <Widget>[
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            gradient: Brand.sweep,
            shape: BoxShape.circle,
            boxShadow: Brand.depth(),
          ),
          child: Icon(icon, size: 38, color: palette.onAccent),
        ),
        const SizedBox(height: 12),
        Text(
          caption,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
            color: palette.textSecondary,
          ),
        ),
      ],
    );
  }
}
