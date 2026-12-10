import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../../../shared/theme/sudoku_palette.dart';
import '../../domain/settings/game_settings.dart';
import '../controller/game_controller.dart';

Future<void> showSettingsSheet(
  BuildContext context,
  GameController controller,
) {
  return showAppBottomSheet<void>(
    context: context,
    title: context.tr('sudoku.settings'),
    builder: (sheetContext) => SettingsSheet(controller: controller),
  );
}

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key, required this.controller});

  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final theme = DevCore.locator<ThemeController>();
    final locales = DevCore.locator<LocaleController>();
    final palette = SudokuPalette.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[controller, theme, locales]),
      builder: (context, _) {
        final settings = controller.settings;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _SwitchRow(
                icon: Icons.volume_up_rounded,
                label: context.tr('sudoku.settings.sound'),
                value: settings.soundEnabled,
                onChanged: (value) => controller.updateSettings(
                  settings.copyWith(soundEnabled: value),
                ),
              ),
              _SwitchRow(
                icon: Icons.vibration_rounded,
                label: context.tr('sudoku.settings.haptics'),
                value: settings.hapticsEnabled,
                onChanged: (value) => controller.updateSettings(
                  settings.copyWith(hapticsEnabled: value),
                ),
              ),
              _SwitchRow(
                icon: Icons.grid_on_rounded,
                label: context.tr('sudoku.settings.highlight'),
                value: settings.highlightRelated,
                onChanged: (value) => controller.updateSettings(
                  settings.copyWith(highlightRelated: value),
                ),
              ),
              _SwitchRow(
                icon: Icons.timer_outlined,
                label: context.tr('sudoku.settings.timer'),
                value: settings.showTimer,
                onChanged: (value) => controller.updateSettings(
                  settings.copyWith(showTimer: value),
                ),
              ),
              const SizedBox(height: 12),
              _Label(context.tr('sudoku.settings.mistakeLimit'), palette),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: <ButtonSegment<int>>[
                  for (final option in GameSettings.mistakeLimitOptions)
                    ButtonSegment<int>(
                      value: option,
                      label: Text(
                        option == 0
                            ? context.tr('sudoku.settings.unlimited')
                            : '$option',
                      ),
                    ),
                ],
                selected: <int>{settings.mistakeLimit},
                onSelectionChanged: (selection) => controller.updateSettings(
                  settings.copyWith(mistakeLimit: selection.first),
                ),
              ),
              const SizedBox(height: 18),
              _Label(context.tr('sudoku.settings.theme'), palette),
              SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: <ButtonSegment<ThemeMode>>[
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.system,
                    icon: const Icon(Icons.brightness_auto_rounded),
                    label: Text(context.tr('sudoku.settings.themeSystem')),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.light,
                    icon: const Icon(Icons.light_mode_rounded),
                    label: Text(context.tr('sudoku.settings.themeLight')),
                  ),
                  ButtonSegment<ThemeMode>(
                    value: ThemeMode.dark,
                    icon: const Icon(Icons.dark_mode_rounded),
                    label: Text(context.tr('sudoku.settings.themeDark')),
                  ),
                ],
                selected: <ThemeMode>{theme.mode},
                onSelectionChanged: (selection) =>
                    theme.setMode(selection.first),
              ),
              const SizedBox(height: 18),
              _Label(context.tr('sudoku.settings.language'), palette),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const <ButtonSegment<String>>[
                  ButtonSegment<String>(value: 'en', label: Text('English')),
                  ButtonSegment<String>(value: 'ar', label: Text('العربية')),
                ],
                selected: <String>{locales.locale.languageCode},
                onSelectionChanged: (selection) =>
                    locales.setLocale(Locale(selection.first)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, this.palette);

  final String text;
  final SudokuPalette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: palette.textSecondary,
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      value: value,
      onChanged: onChanged,
      title: Row(
        children: <Widget>[
          Icon(icon, size: 22, color: palette.accent),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: palette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
