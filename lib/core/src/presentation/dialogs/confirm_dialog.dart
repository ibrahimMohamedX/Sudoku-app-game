import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../../theme/theme.dart';
import '../widgets/main_button.dart';
import 'app_dialog_route.dart';

Future<bool?> confirmDialog(BuildContext context, {required String message}) {
  return showAppDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext);
      final palette = dialogContext.palette;
      return AppDialogSurface(
        child: AppDialogLayout(
          status: AppStatus.warning,
          title: l10n.text('app.areYouSure'),
          message: message,
          actions: <Widget>[
            MainButton(
              fill: true,
              height: AppSizes.controlMd,
              text: l10n.text('app.cancel'),
              bgColor: palette.surfaceSunken,
              textColor: palette.textPrimary,
              onTap: () {
                Navigator.of(dialogContext, rootNavigator: true).pop(false);
              },
            ),
            MainButton(
              fill: true,
              height: AppSizes.controlMd,
              text: l10n.text('app.yes'),
              bgColor: palette.danger.main,
              textColor: palette.danger.onMain,
              onTap: () {
                Navigator.of(dialogContext, rootNavigator: true).pop(true);
              },
            ),
          ],
        ),
      );
    },
  );
}
