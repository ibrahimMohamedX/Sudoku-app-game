import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../localization/app_localizations.dart';
import '../../theme/theme.dart';

class AppOtpField extends StatefulWidget {
  const AppOtpField({
    super.key,
    this.length = 6,
    this.onChanged,
    this.onCompleted,
    this.autofocus = false,
    this.enabled = true,
    this.errorText,
    this.controller,
    this.semanticLabel,
  });

  final int length;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final bool autofocus;
  final bool enabled;
  final String? errorText;
  final TextEditingController? controller;
  final String? semanticLabel;

  @override
  State<AppOtpField> createState() => _AppOtpFieldState();
}

class _AppOtpFieldState extends State<AppOtpField> {
  late TextEditingController _controller;
  late bool _owns;
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _attach();
    _focus.addListener(_sync);
  }

  void _attach() {
    _owns = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_sync);
  }

  @override
  void didUpdateWidget(covariant AppOtpField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      final previous = _controller;
      final owned = _owns;
      previous.removeListener(_sync);
      _attach();
      if (owned) {
        WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
      }
    }
    if (_owns &&
        oldWidget.length != widget.length &&
        _controller.text.length > widget.length) {
      _controller.text = _controller.text.substring(0, widget.length);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_sync);
    _focus.removeListener(_sync);
    _focus.dispose();
    if (_owns) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _sync() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleChanged(String value) {
    widget.onChanged?.call(value);
    if (value.length == widget.length) {
      widget.onCompleted?.call(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = _controller.text;
    final hasError = widget.errorText != null;
    final duration = AppMotion.scaled(context, AppDurations.fast);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Directionality(
          textDirection: TextDirection.ltr,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.enabled ? _focus.requestFocus : null,
            child: Stack(
              children: <Widget>[
                ExcludeSemantics(
                  child: Row(
                    children: <Widget>[
                      for (
                        var index = 0;
                        index < widget.length;
                        index++
                      ) ...<Widget>[
                        if (index > 0) const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AnimatedContainer(
                            duration: duration,
                            curve: AppCurves.standard,
                            height: AppSizes.controlLg,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: palette.surface,
                              borderRadius: context.shape.inputRadius,
                              border: Border.all(
                                color: hasError
                                    ? palette.danger.main
                                    : (_focus.hasFocus &&
                                              index ==
                                                  (text.length < widget.length
                                                      ? text.length
                                                      : widget.length - 1)
                                          ? palette.accent
                                          : palette.inputBorder),
                                width: _focus.hasFocus && index == text.length
                                    ? 2
                                    : 1.5,
                              ),
                            ),
                            child: Text(
                              index < text.length ? text[index] : '',
                              style: AppTextStyles.tabular(
                                context.textStyles.headlineSmall.copyWith(
                                  color: palette.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Positioned.fill(
                  child: Opacity(
                    opacity: 0,
                    alwaysIncludeSemantics: true,
                    child: Semantics(
                      label:
                          widget.semanticLabel ??
                          AppLocalizations.of(context).text('app.otp'),
                      child: TextField(
                        controller: _controller,
                        focusNode: _focus,
                        enabled: widget.enabled,
                        autofocus: widget.autofocus,
                        keyboardType: TextInputType.number,
                        maxLength: widget.length,
                        showCursor: false,
                        enableInteractiveSelection: false,
                        autofillHints: const <String>[
                          AutofillHints.oneTimeCode,
                        ],
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: _handleChanged,
                        decoration: const InputDecoration(
                          counterText: '',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              widget.errorText!,
              style: context.textStyles.bodySmall.copyWith(
                color: palette.danger.main,
              ),
            ),
          ),
      ],
    );
  }
}
