import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../../theme/theme.dart';
import '../animations/app_pressable.dart';

class MainNumPad extends StatelessWidget {
  const MainNumPad({
    super.key,
    required this.onKey,
    required this.onDelete,
    required this.onClear,
  });

  final ValueChanged<String> onKey;
  final VoidCallback onDelete;
  final VoidCallback onClear;

  static const List<_KeyData> _digitKeys = <_KeyData>[
    _KeyData(label: '1', sub: ''),
    _KeyData(label: '2', sub: 'ABC'),
    _KeyData(label: '3', sub: 'DEF'),
    _KeyData(label: '4', sub: 'GHI'),
    _KeyData(label: '5', sub: 'JKL'),
    _KeyData(label: '6', sub: 'MNO'),
    _KeyData(label: '7', sub: 'PQRS'),
    _KeyData(label: '8', sub: 'TUV'),
    _KeyData(label: '9', sub: 'WXYZ'),
  ];

  static const double _gap = 10;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: AppSpacing.allLg,
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: context.shape.cardRadius,
          border: Border.all(color: palette.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (var row = 0; row < 3; row++) ...<Widget>[
              Row(
                children: <Widget>[
                  for (var col = 0; col < 3; col++) ...<Widget>[
                    if (col > 0) const SizedBox(width: _gap),
                    Expanded(
                      child: _DigitKey(
                        label: _digitKeys[row * 3 + col].label,
                        sub: _digitKeys[row * 3 + col].sub,
                        onTap: () => onKey(_digitKeys[row * 3 + col].label),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: _gap),
            ],
            Row(
              children: <Widget>[
                Expanded(
                  child: _ActionKey(
                    icon: Icons.backspace_outlined,
                    label: l10n.text('app.delete'),
                    background: palette.danger.container,
                    foreground: palette.danger.onContainer,
                    onTap: onDelete,
                  ),
                ),
                const SizedBox(width: _gap),
                Expanded(
                  child: _DigitKey(
                    label: '0',
                    sub: '',
                    onTap: () => onKey('0'),
                  ),
                ),
                const SizedBox(width: _gap),
                Expanded(
                  child: _ActionKey(
                    icon: Icons.close_rounded,
                    label: l10n.text('app.clear'),
                    background: palette.warning.container,
                    foreground: palette.warning.onContainer,
                    onTap: onClear,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DigitKey extends StatelessWidget {
  const _DigitKey({
    required this.label,
    required this.sub,
    required this.onTap,
  });

  final String label;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = context.shape.inputRadius;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceSunken,
        borderRadius: radius,
      ),
      child: AppPressable(
        borderRadius: radius,
        onTap: onTap,
        semanticLabel: label,
        child: SizedBox(
          height: 58,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                label,
                style: AppTextStyles.tabular(
                  context.textStyles.headlineMedium.copyWith(
                    color: palette.textPrimary,
                    height: 1,
                  ),
                ),
              ),
              if (sub.isNotEmpty) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  sub,
                  style: context.textStyles.caption.copyWith(
                    color: palette.textTertiary,
                    fontSize: 9,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionKey extends StatelessWidget {
  const _ActionKey({
    required this.icon,
    required this.label,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = context.shape.inputRadius;
    return DecoratedBox(
      decoration: BoxDecoration(color: background, borderRadius: radius),
      child: AppPressable(
        borderRadius: radius,
        onTap: onTap,
        semanticLabel: label,
        child: SizedBox(
          height: 58,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, color: foreground, size: 20),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.labelSmall.copyWith(
                  color: foreground,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KeyData {
  const _KeyData({required this.label, required this.sub});

  final String label;
  final String sub;
}
