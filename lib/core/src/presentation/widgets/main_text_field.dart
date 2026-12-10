import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../responsive/responsive.dart';
import '../../theme/theme.dart';
import '../../localization/app_localizations.dart';
import '../../utils/validators/validator_type.dart';
import '../../utils/validators/validators.dart';

class MainTextField extends StatefulWidget {
  const MainTextField({
    super.key,
    this.hintText,
    this.suffixIcon,
    this.obscureText = false,
    this.controller,
    this.type,
    this.showLabel = false,
    this.labelText,
    this.minLines = 1,
    this.maxLines = 1,
    this.isEnabled = true,
    this.prefixIcon,
    this.widthFactor,
    this.onTap,
    this.isRequired = true,
    this.onChanged,
    this.requiredMark = false,
    this.initialValue,
    this.isDate = false,
    this.isTime = false,
    this.keyboardType,
    this.readOnly = false,
    this.autofocus = false,
    this.contentPadding,
  });

  final ValidatorType? type;
  final String? hintText;
  final String? labelText;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextEditingController? controller;
  final bool showLabel;
  final int? minLines;
  final int? maxLines;
  final bool isEnabled;
  final Widget? prefixIcon;
  final double? widthFactor;
  final void Function()? onTap;
  final void Function(String)? onChanged;
  final bool isRequired;
  final bool requiredMark;
  final String? initialValue;
  final bool isDate;
  final bool isTime;
  final TextInputType? keyboardType;
  final bool readOnly;
  final bool autofocus;
  final EdgeInsetsGeometry? contentPadding;

  @override
  State<MainTextField> createState() => _MainTextFieldState();
}

class _MainTextFieldState extends State<MainTextField> {
  final GlobalKey<FormFieldState<String>> _fieldKey =
      GlobalKey<FormFieldState<String>>();
  final FocusNode _focusNode = FocusNode();
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  InputDecoration _getInputDecoration() {
    return InputDecoration(
      enabled: widget.isEnabled,
      hintText: widget.hintText ?? '',
      contentPadding: widget.contentPadding,
      suffixIcon: widget.obscureText
          ? _buildVisibilityIcon()
          : widget.suffixIcon,
      prefixIcon: widget.prefixIcon,
    );
  }

  Widget _buildVisibilityIcon() {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: l10n.text(_isVisible ? 'app.hidePassword' : 'app.showPassword'),
      color: context.palette.textSecondary,
      onPressed: () {
        setState(() {
          _isVisible = !_isVisible;
        });
      },
      icon: Icon(
        _isVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (widget.showLabel) ...<Widget>[
          Row(
            children: <Widget>[
              Text(
                widget.labelText ?? '',
                style: context.textStyles.labelMedium.copyWith(
                  color: context.palette.textPrimary,
                ),
              ),
              if (widget.requiredMark)
                Text(
                  ' *',
                  style: context.textStyles.labelMedium.copyWith(
                    color: context.palette.danger.main,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        InkWell(
          borderRadius: context.shape.inputRadius,
          onTap: _handleTap,
          child: SizedBox(
            width: Responsive.width(context, widget.widthFactor),
            child: _buildDefaultTextField(),
          ),
        ),
      ],
    );
  }

  VoidCallback? _handleTap() {
    if (widget.isDate && widget.controller != null) {
      return _pickDate;
    }
    if (widget.isTime && widget.controller != null) {
      return _pickTime;
    }
    return widget.onTap;
  }

  String? _validateField(String? value) {
    if (!widget.isRequired) {
      return null;
    }
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context).text('validator.required');
    }
    final type = widget.type;
    if (type == null) {
      return null;
    }
    return switch (type) {
      ValidatorType.email => Validators.email(value),
      ValidatorType.password => Validators.password(value),
      ValidatorType.easyPassword => Validators.easyPassword(value),
      ValidatorType.phoneNumber => Validators.phoneNumber(value),
      ValidatorType.number => Validators.number(value),
      ValidatorType.required => Validators.required(value),
      ValidatorType.minLength => null,
      ValidatorType.confirmPassword => null,
    };
  }

  Widget _buildDefaultTextField() {
    return TextFormField(
      autofocus: widget.autofocus,
      readOnly: widget.readOnly,
      showCursor: true,
      keyboardType: widget.keyboardType,
      initialValue: widget.initialValue,
      key: _fieldKey,
      minLines: widget.minLines ?? 1,
      maxLines: widget.maxLines ?? 1,
      focusNode: _focusNode,
      controller: widget.controller,
      obscureText: widget.obscureText && !_isVisible,
      cursorColor: context.palette.accent,
      style: context.textStyles.bodyLarge.copyWith(
        color: context.palette.textPrimary,
      ),
      onChanged: widget.onChanged,
      validator: _validateField,
      decoration: _getInputDecoration(),
    );
  }

  Future<void> _pickDate() async {
    final DateTime? selectedDate = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      initialDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (selectedDate != null && mounted) {
      widget.controller?.text = intl.DateFormat(
        'dd/MM/yyyy',
      ).format(selectedDate);
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay? selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (selectedTime != null && mounted) {
      widget.controller?.text = selectedTime.format(context);
    }
  }
}
