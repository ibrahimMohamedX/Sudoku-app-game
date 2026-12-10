import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../../theme/theme.dart';

class AppSelectItem<T> {
  const AppSelectItem({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    super.key,
    required this.items,
    required this.onChanged,
    this.value,
    this.label,
    this.hint,
    this.helper,
    this.errorText,
    this.validator,
    this.prefixIcon,
    this.enabled = true,
  });

  final List<AppSelectItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final T? value;
  final String? label;
  final String? hint;
  final String? helper;
  final String? errorText;
  final FormFieldValidator<T>? validator;
  final IconData? prefixIcon;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final prefix = prefixIcon;
    return DropdownButtonFormField<T>(
      key: ValueKey<T?>(value),
      initialValue: value,
      isExpanded: true,
      borderRadius: context.shape.inputRadius,
      dropdownColor: palette.surfaceRaised,
      icon: Icon(
        Icons.keyboard_arrow_down_rounded,
        color: palette.textSecondary,
      ),
      style: context.textStyles.bodyLarge.copyWith(color: palette.textPrimary),
      validator: validator,
      onChanged: enabled ? onChanged : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint ?? AppLocalizations.of(context).text('app.selectOption'),
        helperText: helper,
        errorText: errorText,
        prefixIcon: prefix == null ? null : Icon(prefix, size: AppSizes.iconMd),
      ),
      items: <DropdownMenuItem<T>>[
        for (final item in items)
          DropdownMenuItem<T>(
            value: item.value,
            child: Row(
              children: <Widget>[
                if (item.icon != null) ...<Widget>[
                  Icon(
                    item.icon,
                    size: AppSizes.iconSm,
                    color: palette.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  child: Text(item.label, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
