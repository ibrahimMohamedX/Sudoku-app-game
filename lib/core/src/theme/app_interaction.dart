import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum AppFeedbackMode { adaptive, overlay, ripple, none }

@immutable
class AppFeedbackSpec {
  const AppFeedbackSpec({
    required this.hover,
    required this.press,
    required this.ripple,
    required this.scale,
  });

  static const AppFeedbackSpec overlay = AppFeedbackSpec(
    hover: true,
    press: true,
    ripple: false,
    scale: true,
  );

  static const AppFeedbackSpec pointer = AppFeedbackSpec(
    hover: true,
    press: true,
    ripple: false,
    scale: false,
  );

  static const AppFeedbackSpec rippleFeedback = AppFeedbackSpec(
    hover: true,
    press: false,
    ripple: true,
    scale: false,
  );

  static const AppFeedbackSpec none = AppFeedbackSpec(
    hover: false,
    press: false,
    ripple: false,
    scale: false,
  );

  final bool hover;
  final bool press;
  final bool ripple;
  final bool scale;
}

@immutable
class AppInteractionStyle extends ThemeExtension<AppInteractionStyle> {
  const AppInteractionStyle({
    this.feedback = AppFeedbackMode.adaptive,
    this.pressScale,
    this.rippleDuration = const Duration(milliseconds: 520),
    this.showFocusRing = true,
  });

  final AppFeedbackMode feedback;
  final double? pressScale;
  final Duration rippleDuration;
  final bool showFocusRing;

  AppFeedbackSpec resolve(TargetPlatform platform) {
    switch (feedback) {
      case AppFeedbackMode.overlay:
        return AppFeedbackSpec.overlay;
      case AppFeedbackMode.ripple:
        return AppFeedbackSpec.rippleFeedback;
      case AppFeedbackMode.none:
        return AppFeedbackSpec.none;
      case AppFeedbackMode.adaptive:
        if (kIsWeb) {
          return AppFeedbackSpec.pointer;
        }
        return switch (platform) {
          TargetPlatform.android ||
          TargetPlatform.fuchsia => AppFeedbackSpec.rippleFeedback,
          TargetPlatform.iOS => AppFeedbackSpec.overlay,
          TargetPlatform.windows ||
          TargetPlatform.macOS ||
          TargetPlatform.linux => AppFeedbackSpec.pointer,
        };
    }
  }

  static AppInteractionStyle of(BuildContext context) {
    return Theme.of(context).extension<AppInteractionStyle>() ??
        const AppInteractionStyle();
  }

  @override
  AppInteractionStyle copyWith({
    AppFeedbackMode? feedback,
    double? pressScale,
    Duration? rippleDuration,
    bool? showFocusRing,
  }) {
    return AppInteractionStyle(
      feedback: feedback ?? this.feedback,
      pressScale: pressScale ?? this.pressScale,
      rippleDuration: rippleDuration ?? this.rippleDuration,
      showFocusRing: showFocusRing ?? this.showFocusRing,
    );
  }

  @override
  AppInteractionStyle lerp(
    ThemeExtension<AppInteractionStyle>? other,
    double t,
  ) {
    if (other is! AppInteractionStyle) {
      return this;
    }
    return t < 0.5 ? this : other;
  }
}

extension AppInteractionContext on BuildContext {
  AppInteractionStyle get interactionStyle => AppInteractionStyle.of(this);

  AppFeedbackSpec get feedbackSpec {
    return AppInteractionStyle.of(this).resolve(Theme.of(this).platform);
  }
}
