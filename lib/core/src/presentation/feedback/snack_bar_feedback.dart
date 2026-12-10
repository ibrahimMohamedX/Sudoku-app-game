import 'package:flutter/material.dart';

import '../../errors/failure.dart';
import '../../localization/app_localizations.dart';
import '../../navigation/core_navigator_key.dart';
import '../../theme/theme.dart';
import 'app_feedback.dart';
import 'failure_messages.dart';

class SnackBarFeedback implements AppFeedback {
  SnackBarFeedback({GlobalKey<NavigatorState>? navigatorKey})
    : _overrideKey = navigatorKey;

  final GlobalKey<NavigatorState>? _overrideKey;

  BuildContext? get _context =>
      (_overrideKey ?? coreNavigatorKey).currentContext;

  @override
  void success({required String message, String? title}) {
    _show(AppStatus.success, Icons.check_circle_rounded, message, title);
  }

  @override
  void error({required String message, String? title}) {
    _show(AppStatus.danger, Icons.error_rounded, message, title);
  }

  @override
  void warning({required String message, String? title}) {
    _show(AppStatus.warning, Icons.warning_rounded, message, title);
  }

  @override
  void info({required String message, String? title}) {
    _show(AppStatus.info, Icons.info_rounded, message, title);
  }

  @override
  void failure(Failure failure, {String? title}) {
    final context = _context;
    final text = context == null
        ? failure.message
        : failure.localized(AppLocalizations.of(context));
    error(message: text, title: title);
  }

  void _show(AppStatus status, IconData icon, String message, String? title) {
    final context = _context;
    if (context == null || !context.mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      return;
    }
    final colors = context.palette.status(status);
    final text = title == null || title.isEmpty ? message : '$title\n$message';
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: colors.container,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        margin: const EdgeInsets.all(AppSpacing.lg),
        shape: RoundedRectangleBorder(
          borderRadius: context.shape.buttonRadius,
          side: BorderSide(color: colors.main.withValues(alpha: 0.35)),
        ),
        content: Row(
          children: <Widget>[
            Icon(icon, color: colors.main, size: AppSizes.iconMd),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.bodyMedium.copyWith(
                  color: colors.onContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
