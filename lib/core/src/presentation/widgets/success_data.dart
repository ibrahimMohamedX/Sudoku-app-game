import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../../theme/theme.dart';
import '../animations/app_reveal.dart';
import '../animations/status_icon.dart';
import 'app_button.dart';

class SuccessData extends StatelessWidget {
  const SuccessData({
    super.key,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final detail = message;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: AppReveal(
          child: Semantics(
            liveRegion: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const AnimatedStatusIcon(
                  status: AppStatus.success,
                  size: AppSizes.statusBadge + 8,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  title ?? l10n.text('state.success'),
                  textAlign: TextAlign.center,
                  style: context.textStyles.titleLarge.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                if (detail != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    detail,
                    textAlign: TextAlign.center,
                    style: context.textStyles.bodyMedium.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
                if (onAction != null && actionLabel != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(label: actionLabel!, onPressed: onAction),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
