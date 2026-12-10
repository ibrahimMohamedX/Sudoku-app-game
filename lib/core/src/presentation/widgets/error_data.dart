import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../../theme/theme.dart';
import '../animations/app_reveal.dart';
import '../animations/status_icon.dart';
import 'main_button.dart';

class ErrorData extends StatelessWidget {
  const ErrorData({super.key, this.message, this.onRetry, this.retryLabel});

  final String? message;
  final VoidCallback? onRetry;
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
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
                  status: AppStatus.danger,
                  size: AppSizes.statusBadge + 8,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  message ?? l10n.text('state.error'),
                  textAlign: TextAlign.center,
                  style: context.textStyles.titleMedium.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                if (onRetry != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xl),
                  MainButton(
                    text: retryLabel ?? l10n.text('state.retry'),
                    onTap: onRetry,
                    height: AppSizes.controlMd,
                    widthFactor: 0.5,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
