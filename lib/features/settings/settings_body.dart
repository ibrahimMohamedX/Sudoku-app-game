import 'package:flutter/material.dart';
import 'package:sudoku/core/core.dart';

import '../../shared/settings/play_mode.dart';
import '../../shared/settings/play_plan.dart';
import '../../shared/theme/sudoku_palette.dart';
import '../game/domain/settings/game_settings.dart';
import '../onboarding/mistake_limit_ask.dart';
import '../game/presentation/controller/game_controller.dart';

/// The settings themselves, with no chrome of their own. The settings page
/// wraps them in a Scaffold; nothing else opens them.
class SettingsBody extends StatelessWidget {
  const SettingsBody({
    super.key,
    required this.controller,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 32),
  });

  final GameController controller;
  final EdgeInsets padding;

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
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _PlayStyleSection(palette: palette),
              const SizedBox(height: 18),
              _HomePlanSection(palette: palette),
              const SizedBox(height: 18),
              _Section(
                title: context.tr('sudoku.settings.group.audio'),
                palette: palette,
                children: <Widget>[
                  _VolumeRow(
                    icon: Icons.graphic_eq_rounded,
                    label: context.tr('sudoku.settings.sound'),
                    enabled: settings.soundEnabled,
                    volume: settings.sfxVolume,
                    onToggle: (value) => controller.updateSettings(
                      settings.copyWith(soundEnabled: value),
                    ),
                    onVolume: (value) => controller.updateSettings(
                      settings.copyWith(sfxVolume: value),
                      persist: false,
                    ),
                    onVolumeEnd: (value) {
                      controller.updateSettings(
                        settings.copyWith(sfxVolume: value),
                      );
                      controller.feedback.tone(5);
                    },
                  ),
                  _VolumeRow(
                    icon: Icons.music_note_rounded,
                    label: context.tr('sudoku.settings.music'),
                    enabled: settings.musicEnabled,
                    volume: settings.musicVolume,
                    onToggle: (value) => controller.updateSettings(
                      settings.copyWith(musicEnabled: value),
                    ),
                    onVolume: (value) => controller.updateSettings(
                      settings.copyWith(musicVolume: value),
                      persist: false,
                    ),
                    onVolumeEnd: (value) => controller.updateSettings(
                      settings.copyWith(musicVolume: value),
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
                ],
              ),
              const SizedBox(height: 14),
              _Section(
                title: context.tr('sudoku.settings.group.game'),
                palette: palette,
                children: <Widget>[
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
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.favorite_rounded,
                        size: 22,
                        color: palette.error,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          context.tr('sudoku.settings.mistakeLimit'),
                          style: _labelStyle(palette),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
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
                    onSelectionChanged: (selection) async {
                      final limit = selection.first;
                      if (limit == settings.mistakeLimit) {
                        return;
                      }
                      // Not changed except by confirming it.
                      final ok = await confirmMistakeLimit(context, limit);
                      if (!ok) {
                        return;
                      }
                      await controller.updateSettings(
                        settings.copyWith(mistakeLimit: limit),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.tr('sudoku.settings.nextGame'),
                    style: TextStyle(
                      fontSize: 12,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _Section(
                title: context.tr('sudoku.settings.group.look'),
                palette: palette,
                children: <Widget>[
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
                  const SizedBox(height: 12),
                  SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: const <ButtonSegment<String>>[
                      ButtonSegment<String>(
                        value: 'en',
                        label: Text('English'),
                      ),
                      ButtonSegment<String>(
                        value: 'ar',
                        label: Text('العربية'),
                      ),
                    ],
                    selected: <String>{locales.locale.languageCode},
                    onSelectionChanged: (selection) =>
                        locales.setLocale(Locale(selection.first)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  static TextStyle _labelStyle(SudokuPalette palette) {
    return TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w500,
      color: palette.textPrimary,
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.palette,
    required this.children,
  });

  final String title;
  final SudokuPalette palette;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 6, bottom: 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: palette.textSecondary,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          decoration: BoxDecoration(
            color: palette.surfaceStrong.withValues(
              alpha: palette.isDark ? 0.55 : 0.6,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    );
  }
}

class _VolumeRow extends StatelessWidget {
  const _VolumeRow({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.volume,
    required this.onToggle,
    required this.onVolume,
    required this.onVolumeEnd,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final double volume;
  final ValueChanged<bool> onToggle;
  final ValueChanged<double> onVolume;
  final ValueChanged<double> onVolumeEnd;

  @override
  Widget build(BuildContext context) {
    final palette = SudokuPalette.of(context);
    return Column(
      children: <Widget>[
        _SwitchRow(
          icon: icon,
          label: label,
          value: enabled,
          onChanged: onToggle,
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: enabled
              ? SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 5,
                    activeTrackColor: palette.accent,
                    inactiveTrackColor: palette.accent.withValues(alpha: 0.18),
                    thumbColor: palette.accent,
                    overlayColor: palette.accent.withValues(alpha: 0.14),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.volume_mute_rounded,
                        size: 18,
                        color: palette.textSecondary,
                      ),
                      Expanded(
                        child: Slider(
                          value: volume,
                          onChanged: onVolume,
                          onChangeEnd: onVolumeEnd,
                          semanticFormatterCallback: (value) =>
                              '${(value * 100).round()}%',
                        ),
                      ),
                      Icon(
                        Icons.volume_up_rounded,
                        size: 18,
                        color: palette.textSecondary,
                      ),
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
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
      dense: true,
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

class _PlayStyleSection extends StatefulWidget {
  const _PlayStyleSection({required this.palette});

  final SudokuPalette palette;

  @override
  State<_PlayStyleSection> createState() => _PlayStyleSectionState();
}

class _PlayStyleSectionState extends State<_PlayStyleSection> {
  final PlayModeStore _store = PlayModeStore();
  late PlayMode _mode = _store.mode;

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    return _Section(
      title: context.tr('sudoku.settings.group.play'),
      palette: palette,
      children: <Widget>[
        for (final mode in PlayMode.values)
          InkWell(
            onTap: () {
              setState(() => _mode = mode);
              _store.save(mode);
            },
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: <Widget>[
                  Icon(
                    _mode == mode
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    size: 20,
                    color: _mode == mode ? palette.accent : palette.textSecondary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.tr(mode.labelKey),
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  if (mode.teaches)
                    Text(
                      context.tr('sudoku.settings.teaches'),
                      style: TextStyle(fontSize: 11, color: palette.textSecondary),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _HomePlanSection extends StatefulWidget {
  const _HomePlanSection({required this.palette});

  final SudokuPalette palette;

  @override
  State<_HomePlanSection> createState() => _HomePlanSectionState();
}

class _HomePlanSectionState extends State<_HomePlanSection> {
  final PlayPlanStore _store = PlayPlanStore();
  late PlayPlan _plan = _store.plan;

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    return _Section(
      title: context.tr('sudoku.settings.group.home'),
      palette: palette,
      children: <Widget>[
        for (final plan in PlayPlan.values)
          InkWell(
            onTap: () {
              setState(() => _plan = plan);
              _store.save(plan);
            },
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: <Widget>[
                  Icon(
                    _plan == plan
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    size: 20,
                    color: _plan == plan
                        ? palette.accent
                        : palette.textSecondary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.tr(plan.labelKey),
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
