import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../../theme/theme.dart';
import '../../responsive/responsive.dart';

class MainDropdown extends StatefulWidget {
  const MainDropdown({
    super.key,
    required this.showLabel,
    this.labelText,
    required this.hintText,
    this.initialValue,
    this.isRequired = true,
    this.requiredMark = false,
    this.errorText,
    this.width,
    this.dropdownMenuEntries,
    this.controller,
    this.onSelected,
    this.onTap,
    this.menuHeight,
  });

  final List<DropdownMenuEntry<dynamic>>? dropdownMenuEntries;
  final bool showLabel;
  final String? labelText;
  final String hintText;
  final String? initialValue;
  final bool isRequired;
  final bool requiredMark;
  final String? errorText;
  final double? width;
  final TextEditingController? controller;
  final void Function(dynamic)? onSelected;
  final void Function()? onTap;
  final double? menuHeight;

  @override
  State<MainDropdown> createState() => _MainDropdownState();
}

class _MainDropdownState extends State<MainDropdown> {
  bool hasError = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showLabel) ...[
          Row(
            children: [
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
          const SizedBox(height: 10),
        ],

        AnimatedContainer(
          width: Responsive.width(context, widget.width),
          duration: AppDurations.normal,
          decoration: BoxDecoration(borderRadius: context.shape.inputRadius),
          child: _defaultDropDown(),
        ),

        if (hasError == true)
          Padding(
            padding: const EdgeInsets.only(top: 8, right: 8),
            child: Text(
              widget.errorText ??
                  AppLocalizations.of(context).text('validator.required'),
              style: context.textStyles.labelMedium.copyWith(
                color: context.palette.danger.main,
              ),
            ),
          ),
      ],
    );
  }

  Widget _defaultDropDown() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        if (widget.onTap != null) {
          widget.onTap!();
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          return DropdownMenu<dynamic>(
            requestFocusOnTap: false,
            enableSearch: false,
            menuHeight: widget.menuHeight ?? 150,
            controller: widget.controller,
            width: widget.width != null
                ? Responsive.width(context, widget.width)
                : constraints.maxWidth,
            expandedInsets: EdgeInsets.zero,
            hintText: widget.hintText,
            initialSelection: widget.initialValue,
            trailingIcon: Icon(
              Icons.keyboard_arrow_down,
              color: context.palette.textPrimary,
            ),
            dropdownMenuEntries: widget.dropdownMenuEntries ?? [],
            onSelected:
                widget.onSelected ??
                (value) {
                  widget.controller?.text = value?.toString() ?? '';
                },
          );
        },
      ),
    );
  }
}
