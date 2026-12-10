import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../../theme/theme.dart';
import '../dialogs/app_dialog_route.dart';
import '../widgets/main_button.dart';

abstract final class AppDialogs {
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    String? confirmLabel,
    String? cancelLabel,
    bool destructive = false,
  }) async {
    if (!context.mounted) {
      return false;
    }
    final l10n = AppLocalizations.of(context);
    final confirmed = await showAppDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final palette = dialogContext.palette;
        return AppDialogSurface(
          child: AppDialogLayout(
            title: title,
            message: message,
            status: destructive ? AppStatus.warning : null,
            actions: <Widget>[
              MainButton(
                fill: true,
                height: AppSizes.controlMd,
                text: cancelLabel ?? l10n.text('app.cancel'),
                bgColor: palette.surfaceSunken,
                textColor: palette.textPrimary,
                onTap: () {
                  Navigator.of(dialogContext, rootNavigator: true).pop(false);
                },
              ),
              MainButton(
                fill: true,
                height: AppSizes.controlMd,
                text: confirmLabel ?? l10n.text('app.confirm'),
                bgColor: destructive ? palette.danger.main : palette.primary,
                textColor: destructive
                    ? palette.danger.onMain
                    : palette.onPrimary,
                onTap: () {
                  Navigator.of(dialogContext, rootNavigator: true).pop(true);
                },
              ),
            ],
          ),
        );
      },
    );
    return confirmed ?? false;
  }

  static Future<void> alert(
    BuildContext context, {
    required String title,
    required String message,
    String? closeLabel,
  }) async {
    if (!context.mounted) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    await showAppDialog<void>(
      context: context,
      builder: (dialogContext) {
        final palette = dialogContext.palette;
        return AppDialogSurface(
          child: AppDialogLayout(
            title: title,
            message: message,
            actions: <Widget>[
              MainButton(
                fill: true,
                height: AppSizes.controlMd,
                text: closeLabel ?? l10n.text('app.ok'),
                bgColor: palette.primary,
                textColor: palette.onPrimary,
                onTap: () {
                  Navigator.of(dialogContext, rootNavigator: true).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  static Future<T?> custom<T>(
    BuildContext context,
    Widget child, {
    bool barrierDismissible = true,
  }) {
    return showAppDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) => child,
    );
  }
}
