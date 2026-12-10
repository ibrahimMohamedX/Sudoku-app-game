import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../../theme/app_interaction.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_spring.dart';

enum AppHaptic { none, selection, light }

@immutable
class AppInteraction {
  const AppInteraction({
    this.hovered = false,
    this.focused = false,
    this.pressed = false,
    this.enabled = true,
    this.spec = AppFeedbackSpec.overlay,
    this.showFocusRing = true,
    this.ripple,
    this.rippleOrigin,
  });

  static const AppInteraction idle = AppInteraction();

  final bool hovered;
  final bool focused;
  final bool pressed;
  final bool enabled;
  final AppFeedbackSpec spec;
  final bool showFocusRing;
  final Animation<double>? ripple;
  final Offset? rippleOrigin;
}

class AppInteractive extends StatefulWidget {
  const AppInteractive({
    super.key,
    required this.builder,
    this.onTap,
    this.onLongPress,
    this.enabled = true,
    this.pressedScale = AppMotion.pressedScale,
    this.cursor,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.semanticValue,
    this.selected,
    this.expanded,
    this.isButton = true,
    this.isControl = false,
    this.excludeChildSemantics = false,
    this.pulse = false,
    this.minTapSize,
    this.haptic = AppHaptic.none,
  });

  final Widget Function(BuildContext context, AppInteraction interaction)
  builder;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool enabled;
  final double pressedScale;
  final MouseCursor? cursor;
  final FocusNode? focusNode;
  final bool autofocus;
  final String? semanticLabel;
  final String? semanticValue;
  final bool? selected;
  final bool? expanded;
  final bool isButton;
  final bool isControl;
  final bool excludeChildSemantics;
  final bool pulse;
  final Size? minTapSize;
  final AppHaptic haptic;

  @override
  State<AppInteractive> createState() => _AppInteractiveState();
}

class _AppInteractiveState extends State<AppInteractive>
    with TickerProviderStateMixin {
  static const Map<ShortcutActivator, Intent> _shortcuts =
      <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
        SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
      };

  late final Map<Type, Action<Intent>> _actions = <Type, Action<Intent>>{
    ActivateIntent: CallbackAction<ActivateIntent>(
      onInvoke: (intent) {
        if (_active) {
          widget.onTap?.call();
        }
        return null;
      },
    ),
  };

  final GlobalKey _visualKey = GlobalKey();
  AnimationController? _press;
  AnimationController? _ripple;
  Offset? _origin;
  AppInteractionStyle _style = const AppInteractionStyle();
  AppFeedbackSpec _spec = AppFeedbackSpec.overlay;
  bool _reduced = false;
  bool _touch = false;
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  bool get _active =>
      widget.enabled && (widget.onTap != null || widget.onLongPress != null);

  double get _scale => _style.pressScale ?? widget.pressedScale;

  bool get _scaling => _spec.scale && !_reduced && _scale != 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _style = AppInteractionStyle.of(context);
    final platform = Theme.of(context).platform;
    _spec = _style.resolve(platform);
    _touch =
        !kIsWeb &&
        (platform == TargetPlatform.android ||
            platform == TargetPlatform.iOS ||
            platform == TargetPlatform.fuchsia);
    final reduced = AppMotion.reduced(context);
    if (reduced && !_reduced) {
      _press?.stop();
      _press?.value = 0;
      _ripple?.stop();
      _ripple?.value = 0;
    }
    _reduced = reduced;
  }

  @override
  void didUpdateWidget(covariant AppInteractive oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_active && (_pressed || _hovered || _focused)) {
      _pressed = false;
      _hovered = false;
      _focused = false;
      _press?.value = 0;
      _ripple?.value = 0;
    }
  }

  @override
  void dispose() {
    _press?.dispose();
    _ripple?.dispose();
    super.dispose();
  }

  void _drive(double target) {
    if (!_scaling) {
      return;
    }
    final controller = _press ??= AnimationController.unbounded(vsync: this);
    controller.animateWith(
      SpringSimulation(
        AppSprings.press,
        controller.value,
        target,
        controller.velocity,
      ),
    );
  }

  void _tap() {
    if (_touch && widget.haptic != AppHaptic.none) {
      final feedback = widget.haptic == AppHaptic.selection
          ? HapticFeedback.selectionClick()
          : HapticFeedback.lightImpact();
      unawaited(feedback.catchError((Object error) {}));
    }
    widget.onTap?.call();
  }

  void _down(TapDownDetails details) {
    final visual = _visualKey.currentContext?.findRenderObject();
    _origin = visual is RenderBox && visual.hasSize
        ? visual.globalToLocal(details.globalPosition)
        : details.localPosition;
    if (!_pressed) {
      setState(() => _pressed = true);
    }
    _drive(1);
    if ((_spec.ripple || widget.pulse) && !_reduced) {
      final controller = _ripple ??= AnimationController(
        vsync: this,
        duration: _style.rippleDuration,
      );
      controller.forward(from: 0);
    }
  }

  void _up() {
    if (_pressed) {
      setState(() => _pressed = false);
    }
    _drive(0);
  }

  @override
  Widget build(BuildContext context) {
    final active = _active;
    final built = widget.builder(
      context,
      AppInteraction(
        hovered: active && _hovered,
        focused: active && _focused,
        pressed: active && _pressed,
        enabled: widget.enabled,
        spec: _spec,
        showFocusRing: _style.showFocusRing,
        ripple: _ripple,
        rippleOrigin: _origin,
      ),
    );
    final content = KeyedSubtree(key: _visualKey, child: built);
    final label = widget.semanticLabel;
    final excludeChildren = widget.excludeChildSemantics && label != null;
    if (!active) {
      if (!widget.isControl && label == null) {
        return content;
      }
      return Semantics(
        button: widget.isButton,
        enabled: false,
        selected: widget.selected,
        expanded: widget.expanded,
        label: label,
        value: widget.semanticValue,
        container: true,
        excludeSemantics: excludeChildren,
        child: content,
      );
    }
    final press = _press;
    Widget result = press == null || !_scaling
        ? content
        : AnimatedBuilder(
            animation: press,
            child: content,
            builder: (context, child) {
              final amount = press.value;
              if (amount == 0) {
                return child!;
              }
              return Transform.scale(
                scale: 1 - (1 - _scale) * amount,
                child: child,
              );
            },
          );
    final minimum = _touch ? widget.minTapSize : null;
    if (minimum != null) {
      result = ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: minimum.width,
          minHeight: minimum.height,
        ),
        child: Center(widthFactor: 1, heightFactor: 1, child: result),
      );
    }
    result = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _down,
      onTapUp: (details) => _up(),
      onTapCancel: _up,
      onTap: widget.onTap == null ? null : _tap,
      onLongPress: widget.onLongPress,
      child: result,
    );
    result = FocusableActionDetector(
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: widget.cursor ?? SystemMouseCursors.click,
      shortcuts: _shortcuts,
      actions: _actions,
      onShowHoverHighlight: (value) {
        if (_hovered != value) {
          setState(() => _hovered = value);
        }
      },
      onShowFocusHighlight: (value) {
        if (_focused != value) {
          setState(() => _focused = value);
        }
      },
      child: result,
    );
    return Semantics(
      button: widget.isButton,
      enabled: true,
      selected: widget.selected,
      expanded: widget.expanded,
      label: label,
      value: widget.semanticValue,
      container: true,
      excludeSemantics: excludeChildren,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: result,
    );
  }
}
