import 'package:flutter/material.dart';

import '../../di/core_locator.dart';
import '../../errors/failure.dart';
import 'app_feedback.dart';
import 'snack_bar_feedback.dart';

class FeedbackListener extends StatefulWidget {
  const FeedbackListener({
    super.key,
    required this.value,
    required this.onFailure,
    required this.child,
    this.onSuccess,
    this.onMessage,
    this.showSuccess = false,
    this.feedback,
  });

  final Object? value;
  final Failure? Function(Object? value) onFailure;
  final Widget child;
  final String? Function(Object? value)? onSuccess;
  final String? Function(Object? value)? onMessage;
  final bool showSuccess;
  final AppFeedback? feedback;

  @override
  State<FeedbackListener> createState() => _FeedbackListenerState();
}

class _FeedbackListenerState extends State<FeedbackListener> {
  Object? _lastValue;

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    if (value == null || identical(value, _lastValue)) {
      return widget.child;
    }
    _lastValue = value;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _handle(value);
    });
    return widget.child;
  }

  AppFeedback _resolveFeedback() {
    final explicit = widget.feedback;
    if (explicit != null) {
      return explicit;
    }
    final locator = CoreLocator.instance;
    if (locator.isRegistered<AppFeedback>()) {
      return locator<AppFeedback>();
    }
    return SnackBarFeedback();
  }

  void _handle(Object? value) {
    final feedback = _resolveFeedback();
    final failure = widget.onFailure(value);
    if (failure != null) {
      feedback.failure(failure);
      return;
    }
    final successMessage = widget.onSuccess?.call(value);
    if (successMessage != null && widget.showSuccess) {
      feedback.success(message: successMessage);
      return;
    }
    final message = widget.onMessage?.call(value);
    if (message != null && message.isNotEmpty) {
      feedback.info(message: message);
    }
  }
}
