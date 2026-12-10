import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../../theme/theme.dart';

class LoadingData extends StatelessWidget {
  const LoadingData({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = message ?? AppLocalizations.of(context).text('state.loading');
    return Center(
      child: Semantics(
        liveRegion: true,
        label: text,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.xl,
          ),
          decoration: BoxDecoration(
            color: palette.surfaceRaised,
            borderRadius: context.shape.cardRadius,
            border: Border.all(color: palette.border),
            boxShadow: palette.shadowMedium,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: palette.accent,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                text,
                style: context.textStyles.labelLarge.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
