import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../../theme/theme.dart';
import '../animations/app_reveal.dart';
import '../animations/status_icon.dart';
import 'main_button.dart';

class EmptyData extends StatelessWidget {
  const EmptyData({
    super.key,
    this.message,
    this.icon = Icons.inbox_rounded,
    this.actionLabel,
    this.onAction,
  });

  final String? message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = message ?? AppLocalizations.of(context).text('state.empty');
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: AppReveal(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AnimatedStatusIcon(
                status: AppStatus.info,
                icon: icon,
                size: AppSizes.statusBadge + 8,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                text,
                textAlign: TextAlign.center,
                style: context.textStyles.titleMedium.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              if (onAction != null && actionLabel != null) ...<Widget>[
                const SizedBox(height: AppSpacing.xl),
                MainButton(
                  text: actionLabel!,
                  onTap: onAction,
                  height: AppSizes.controlMd,
                  widthFactor: 0.5,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
