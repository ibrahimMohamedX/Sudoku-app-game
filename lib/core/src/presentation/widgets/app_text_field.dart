import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../localization/app_localizations.dart';
import '../../theme/theme.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.initialValue,
    this.focusNode,
    this.label,
    this.hint,
    this.helper,
    this.errorText,
    this.prefixIcon,
    this.suffix,
    this.obscure = false,
    this.showClear = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.minLines = 1,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.textAlign = TextAlign.start,
    this.inputFormatters,
    this.autovalidateMode,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final FocusNode? focusNode;
  final String? label;
  final String? hint;
  final String? helper;
  final String? errorText;
  final IconData? prefixIcon;
  final Widget? suffix;
  final bool obscure;
  final bool showClear;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final int minLines;
  final int maxLines;
  final int? maxLength;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final TextAlign textAlign;
  final List<TextInputFormatter>? inputFormatters;
  final AutovalidateMode? autovalidateMode;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late TextEditingController _controller;
  late bool _ownsController;
  bool _hidden = true;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  void _attach() {
    _ownsController = widget.controller == null;
    _controller =
        widget.controller ?? TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      final previous = _controller;
      final owned = _ownsController;
      _attach();
      if (owned) {
        WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
      }
      return;
    }
    if (_ownsController &&
        oldWidget.initialValue != widget.initialValue &&
        _controller.text == (oldWidget.initialValue ?? '')) {
      _controller.text = widget.initialValue ?? '';
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Widget? _buildSuffix(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final hasToggle = widget.obscure;
    final hasClear = widget.showClear && widget.enabled && !widget.readOnly;
    if (!hasToggle && !hasClear && widget.suffix == null) {
      return null;
    }
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (hasClear && _controller.text.isNotEmpty)
              IconButton(
                tooltip: l10n.text('app.clear'),
                icon: const Icon(Icons.close_rounded, size: AppSizes.iconSm),
                color: palette.textSecondary,
                onPressed: () {
                  _controller.clear();
                  widget.onChanged?.call('');
                },
              ),
            if (hasToggle)
              IconButton(
                tooltip: l10n.text(
                  _hidden ? 'app.showPassword' : 'app.hidePassword',
                ),
                icon: Icon(
                  _hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: AppSizes.iconSm + 2,
                ),
                color: palette.textSecondary,
                onPressed: () => setState(() => _hidden = !_hidden),
              ),
            if (widget.suffix != null) widget.suffix!,
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final prefix = widget.prefixIcon;
    return TextFormField(
      controller: _controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      obscureText: widget.obscure && _hidden,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      onTap: widget.onTap,
      minLines: widget.obscure ? 1 : widget.minLines,
      maxLines: widget.obscure ? 1 : widget.maxLines,
      maxLength: widget.maxLength,
      textAlign: widget.textAlign,
      inputFormatters: widget.inputFormatters,
      autovalidateMode: widget.autovalidateMode,
      cursorColor: palette.accent,
      style: context.textStyles.bodyLarge.copyWith(color: palette.textPrimary),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        helperText: widget.helper,
        errorText: widget.errorText,
        prefixIcon: prefix == null ? null : Icon(prefix, size: AppSizes.iconMd),
        suffixIcon: _buildSuffix(context),
      ),
    );
  }
}
