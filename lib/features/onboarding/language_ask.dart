import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../shared/theme/brand.dart';
import '../../shared/theme/sudoku_palette.dart';

/// The first question of the first launch: which language. Both labels are
/// written in their own language, so the answer is readable before the app has
/// settled on one.
Future<Locale?> showLanguageAsk(BuildContext context) {
  return showDialog<Locale>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.55),
    builder: (_) => const LanguageAsk(),
  );
}

class LanguageAsk extends StatelessWidget {
  const LanguageAsk({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    final current = DevCore.locator<LocaleController>().locale.languageCode;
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
                'Choose your language',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'اختر لغتك',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              _LanguageOption(
                label: 'English',
                selected: current != 'ar',
                palette: palette,
                onTap: () => Navigator.of(context).pop(const Locale('en')),
              ),
              const SizedBox(height: 10),
              _LanguageOption(
                label: 'العربية',
                rtl: true,
                selected: current == 'ar',
                palette: palette,
                onTap: () => Navigator.of(context).pop(const Locale('ar')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
    this.rtl = false,
  });

  final String label;
  final bool selected;
  final SudokuPalette palette;
  final VoidCallback onTap;
  final bool rtl;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected
              ? palette.accent.withValues(alpha: palette.isDark ? 0.18 : 0.10)
              : palette.surfaceStrong,
          borderRadius: BorderRadius.circular(BrandShape.rMd),
          border: Border.all(
            color: selected ? palette.accent : palette.gridLine,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 22,
              color: selected ? palette.accent : palette.textSecondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                textDirection: rtl ? TextDirection.rtl : null,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: palette.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
