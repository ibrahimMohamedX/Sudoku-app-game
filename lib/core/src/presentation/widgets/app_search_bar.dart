import 'dart:async';

import 'package:flutter/material.dart';

import '../../localization/app_localizations.dart';
import '../../theme/theme.dart';

class AppSearchBar extends StatefulWidget {
  const AppSearchBar({
    super.key,
    this.controller,
    this.hint,
    this.onChanged,
    this.onSubmitted,
    this.debounce = const Duration(milliseconds: 350),
    this.autofocus = false,
    this.enabled = true,
  });

  final TextEditingController? controller;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Duration debounce;
  final bool autofocus;
  final bool enabled;

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  late TextEditingController _controller;
  late bool _owns;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  void _attach() {
    _owns = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
  }

  @override
  void didUpdateWidget(covariant AppSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      final previous = _controller;
      final owned = _owns;
      _timer?.cancel();
      _attach();
      if (owned) {
        WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_owns) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _emit(String value) {
    _timer?.cancel();
    if (widget.debounce == Duration.zero) {
      widget.onChanged?.call(value);
      return;
    }
    _timer = Timer(widget.debounce, () => widget.onChanged?.call(value));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final shape = OutlineInputBorder(
      borderRadius: context.shape.pillRadius,
      borderSide: BorderSide.none,
    );
    return TextField(
      controller: _controller,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onChanged: _emit,
      onSubmitted: widget.onSubmitted,
      cursorColor: palette.accent,
      style: context.textStyles.bodyLarge.copyWith(color: palette.textPrimary),
      decoration: InputDecoration(
        filled: true,
        fillColor: palette.surfaceSunken,
        hintText: widget.hint ?? l10n.text('app.search'),
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            if (_controller.text.isEmpty) {
              return const SizedBox.shrink();
            }
            return IconButton(
              tooltip: l10n.text('app.clear'),
              icon: const Icon(Icons.close_rounded, size: AppSizes.iconSm),
              onPressed: () {
                _controller.clear();
                _timer?.cancel();
                widget.onChanged?.call('');
              },
            );
          },
        ),
        border: shape,
        enabledBorder: shape,
        disabledBorder: shape,
        focusedBorder: OutlineInputBorder(
          borderRadius: context.shape.pillRadius,
          borderSide: BorderSide(color: palette.accent, width: 2),
        ),
      ),
    );
  }
}
