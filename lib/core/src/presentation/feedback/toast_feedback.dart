import 'dart:async';

import 'package:flutter/material.dart';

import '../../errors/failure.dart';
import '../../localization/app_localizations.dart';
import '../../navigation/core_navigator_key.dart';
import '../../theme/theme.dart';
import '../animations/status_icon.dart';
import 'app_feedback.dart';
import 'failure_messages.dart';

class ToastFeedback implements AppFeedback {
  ToastFeedback({
    GlobalKey<NavigatorState>? navigatorKey,
    this.duration = const Duration(seconds: 3),
  }) : _overrideKey = navigatorKey;

  final GlobalKey<NavigatorState>? _overrideKey;
  final Duration duration;

  OverlayEntry? _entry;
  GlobalKey<_ToastViewState>? _viewKey;
  Timer? _timer;

  BuildContext? get _context =>
      (_overrideKey ?? coreNavigatorKey).currentContext;

  @override
  void success({required String message, String? title}) {
    _show(AppStatus.success, message, title);
  }

  @override
  void error({required String message, String? title}) {
    _show(AppStatus.danger, message, title);
  }

  @override
  void warning({required String message, String? title}) {
    _show(AppStatus.warning, message, title);
  }

  @override
  void info({required String message, String? title}) {
    _show(AppStatus.info, message, title);
  }

  @override
  void failure(Failure failure, {String? title}) {
    final context = _context;
    final text = context == null
        ? failure.message
        : failure.localized(AppLocalizations.of(context));
    error(message: text, title: title);
  }

  void _show(AppStatus status, String message, String? title) {
    final navigatorKey = _overrideKey ?? coreNavigatorKey;
    final overlay = navigatorKey.currentState?.overlay;
    if (overlay == null) {
      return;
    }
    dismiss(animated: false);
    final viewKey = GlobalKey<_ToastViewState>();
    final entry = OverlayEntry(
      builder: (overlayContext) {
        return _ToastView(
          key: viewKey,
          status: status,
          message: message,
          title: title,
          onTap: dismiss,
        );
      },
    );
    overlay.insert(entry);
    _entry = entry;
    _viewKey = viewKey;
    _timer = Timer(duration, dismiss);
  }

  void dismiss({bool animated = true}) {
    _timer?.cancel();
    _timer = null;
    final entry = _entry;
    final view = _viewKey?.currentState;
    _entry = null;
    _viewKey = null;
    if (entry == null) {
      return;
    }
    if (animated && view != null) {
      view.hide(entry.remove);
    } else {
      entry.remove();
    }
  }
}

class _ToastView extends StatefulWidget {
  const _ToastView({
    super.key,
    required this.status,
    required this.message,
    required this.title,
    required this.onTap,
  });

  final AppStatus status;
  final String message;
  final String? title;
  final VoidCallback onTap;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.normal,
      reverseDuration: AppDurations.fast,
    );
    _progress = CurvedAnimation(
      parent: _controller,
      curve: AppCurves.emphasized,
      reverseCurve: AppCurves.exit,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      if (AppMotion.reduced(context) && _controller.isAnimating) {
        _controller.value = _controller.status == AnimationStatus.reverse
            ? 0
            : 1;
      }
      return;
    }
    _started = true;
    if (AppMotion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  void hide(VoidCallback onDone) {
    if (!mounted || AppMotion.reduced(context)) {
      onDone();
      return;
    }
    _controller.reverse().whenComplete(onDone);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = context.shape.cardRadius;
    final heading = widget.title;
    final hasTitle = heading != null && heading.isNotEmpty;
    final messageStyle = context.textStyles.bodyMedium.copyWith(
      color: hasTitle ? palette.textSecondary : palette.textPrimary,
    );
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: FadeTransition(
                opacity: _progress,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, -0.4),
                    end: Offset.zero,
                  ).animate(_progress),
                  child: Semantics(
                    liveRegion: true,
                    container: true,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.centerStart,
                          end: AlignmentDirectional.centerEnd,
                          colors: <Color>[
                            Color.alphaBlend(
                              palette
                                  .status(widget.status)
                                  .main
                                  .withValues(alpha: 0.14),
                              palette.surfaceRaised,
                            ),
                            palette.surfaceRaised,
                          ],
                        ),
                        borderRadius: radius,
                        border: Border.all(
                          color: palette
                              .status(widget.status)
                              .main
                              .withValues(alpha: 0.35),
                        ),
                        boxShadow: palette.shadowHigh,
                      ),
                      child: Material(
                        type: MaterialType.transparency,
                        child: InkWell(
                          borderRadius: radius,
                          onTap: widget.onTap,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.md,
                            ),
                            child: Row(
                              children: <Widget>[
                                AnimatedStatusIcon(
                                  status: widget.status,
                                  size: 36,
                                  halo: false,
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: hasTitle
                                      ? Text.rich(
                                          TextSpan(
                                            children: <InlineSpan>[
                                              TextSpan(
                                                text: heading,
                                                style: context
                                                    .textStyles
                                                    .labelLarge
                                                    .copyWith(
                                                      color:
                                                          palette.textPrimary,
                                                    ),
                                              ),
                                              TextSpan(
                                                text: '\n${widget.message}',
                                                style: messageStyle,
                                              ),
                                            ],
                                          ),
                                          maxLines: 4,
                                          overflow: TextOverflow.ellipsis,
                                        )
                                      : Text(
                                          widget.message,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: messageStyle,
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
