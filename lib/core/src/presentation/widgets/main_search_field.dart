import 'dart:async';

import 'package:flutter/material.dart';
import '../../theme/theme.dart';
import '../../responsive/responsive.dart';

class MainSearchField<T> extends StatefulWidget {
  const MainSearchField({
    super.key,
    required this.data,
    required this.itemBuilder,
    required this.displayStringForOption,

    this.controller,

    this.onChanged,
    this.onSelected,

    this.onLoadMore,
    this.hasMore = true,

    this.isLoading = false,
    this.isLoadingMore = false,

    this.hintText,
    this.labelText,
    this.showLabel = false,
    this.requiredMark = false,
    this.width,
    this.menuHeight = 260,

    this.searchDelay = const Duration(seconds: 1),

    this.prefixIcon,
    this.suffixIcon,

    this.enabled = true,
    this.autofocus = false,

    this.emptyText = 'No results found',
    this.searchHintText = 'Start typing to search',

    this.itemHeight,
  });

  final List<T> data;

  final TextEditingController? controller;

  final ValueChanged<String>? onChanged;

  final ValueChanged<T>? onSelected;

  final VoidCallback? onLoadMore;

  final bool hasMore;

  final bool isLoading;

  final bool isLoadingMore;

  final Widget Function(BuildContext context, T item) itemBuilder;

  final String Function(T item) displayStringForOption;

  final String? hintText;
  final String? labelText;

  final bool showLabel;
  final bool requiredMark;

  final double? width;

  final double menuHeight;

  final Widget? prefixIcon;
  final Widget? suffixIcon;

  final bool enabled;
  final bool autofocus;

  final Duration searchDelay;

  final String emptyText;

  final String searchHintText;

  final double? itemHeight;

  @override
  State<MainSearchField<T>> createState() => _MainSearchFieldState<T>();
}

class _MainSearchFieldState<T> extends State<MainSearchField<T>> {
  late final FocusNode _focusNode;

  late final ScrollController _scrollController;

  TextEditingController? _internalController;

  TextEditingController get _effectiveController {
    return widget.controller ?? _internalController!;
  }

  final GlobalKey _fieldKey = GlobalKey();

  OverlayEntry? _overlayEntry;

  Timer? _debounceTimer;

  String _currentQuery = '';

  bool _loadMoreTriggered = false;

  @override
  void initState() {
    super.initState();

    _focusNode = FocusNode();

    _scrollController = ScrollController();

    _focusNode.addListener(_handleFocusChanged);

    _scrollController.addListener(_handleScroll);

    if (widget.controller == null) {
      _internalController = TextEditingController();
    }
  }

  @override
  void didUpdateWidget(covariant MainSearchField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller == null && widget.controller != null) {
      _internalController?.dispose();
      _internalController = null;
    }

    if (oldWidget.controller != null && widget.controller == null) {
      _internalController = TextEditingController(
        text: oldWidget.controller!.text,
      );
    }

    if (oldWidget.isLoadingMore && !widget.isLoadingMore) {
      _loadMoreTriggered = false;
    }

    if (!widget.hasMore) {
      _loadMoreTriggered = false;
    }

    if (_overlayEntry != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        _refreshOverlay();
      });
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();

    _focusNode.removeListener(_handleFocusChanged);

    _focusNode.dispose();

    _scrollController.removeListener(_handleScroll);

    _scrollController.dispose();

    _internalController?.dispose();

    _closeOverlay();

    super.dispose();
  }

  void _handleFocusChanged() {
    if (!mounted) return;

    if (_focusNode.hasFocus) {
      _openOverlay();
    } else {
      _closeOverlay();
    }
  }

  void _handleTextChanged(String value) {
    _currentQuery = value;

    _loadMoreTriggered = false;

    _debounceTimer?.cancel();

    _debounceTimer = Timer(widget.searchDelay, () {
      if (!mounted) return;

      widget.onChanged?.call(value);

      _scheduleOverlayRefresh();
    });
  }

  void _handleScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    if (widget.isLoading) {
      return;
    }

    if (widget.isLoadingMore) {
      return;
    }

    if (!widget.hasMore) {
      return;
    }

    if (_loadMoreTriggered) {
      return;
    }

    if (widget.onLoadMore == null) {
      return;
    }

    if (widget.data.isEmpty) {
      return;
    }

    final ScrollPosition position = _scrollController.position;

    const double threshold = 100;

    final double distanceToBottom = position.maxScrollExtent - position.pixels;

    if (distanceToBottom > threshold) {
      return;
    }

    _loadMoreTriggered = true;

    widget.onLoadMore!.call();
  }

  void _handleItemSelected(T item) {
    final String displayText = widget.displayStringForOption(item);

    _effectiveController.value = TextEditingValue(
      text: displayText,
      selection: TextSelection.collapsed(offset: displayText.length),
    );

    _currentQuery = displayText;

    final ValueChanged<T>? callback = widget.onSelected;

    if (callback != null) {
      callback(item);
    }

    _closeOverlay();

    if (_focusNode.hasFocus) {
      _focusNode.unfocus();
    }
  }

  Rect? _getFieldRect() {
    final BuildContext? fieldContext = _fieldKey.currentContext;

    if (fieldContext == null) {
      return null;
    }

    final RenderObject? renderObject = fieldContext.findRenderObject();

    if (renderObject is! RenderBox) {
      return null;
    }

    final Offset position = renderObject.localToGlobal(Offset.zero);

    return position & renderObject.size;
  }

  void _openOverlay() {
    if (!mounted) {
      return;
    }

    if (_overlayEntry != null) {
      return;
    }

    final Rect? fieldRect = _getFieldRect();

    if (fieldRect == null) {
      return;
    }

    final Size screenSize = MediaQuery.sizeOf(context);

    final double maxDropdownHeight = screenSize.height * 0.40;

    final double dropdownHeight = widget.menuHeight > maxDropdownHeight
        ? maxDropdownHeight
        : widget.menuHeight;

    final double left = fieldRect.left;

    final double top = fieldRect.bottom + 6;

    final double availableHeight = screenSize.height - top - 10;

    final double actualHeight = dropdownHeight > availableHeight
        ? availableHeight
        : dropdownHeight;

    _overlayEntry = OverlayEntry(
      builder: (overlayContext) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _closeOverlay,
                child: const SizedBox.expand(),
              ),
            ),

            Positioned(
              left: left,
              top: top,
              width: fieldRect.width,
              height: actualHeight,
              child: _buildDropdownMenu(),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _closeOverlay() {
    final OverlayEntry? entry = _overlayEntry;

    if (entry == null) {
      return;
    }

    _overlayEntry = null;

    entry.remove();
  }

  void _refreshOverlay() {
    if (_overlayEntry == null) {
      return;
    }

    _overlayEntry!.markNeedsBuild();
  }

  void _scheduleOverlayRefresh() {
    if (_overlayEntry == null) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _refreshOverlay();
    });
  }

  Widget _buildDropdownMenu() {
    final palette = context.palette;
    return Material(
      color: palette.surfaceRaised,

      elevation: 8,

      shadowColor: palette.scrim,

      borderRadius: context.shape.inputRadius,

      clipBehavior: Clip.antiAlias,

      child: _buildDropdownContent(),
    );
  }

  Widget _buildDropdownContent() {
    if (widget.isLoading && widget.data.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (!widget.isLoading && widget.data.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            _currentQuery.isEmpty ? widget.searchHintText : widget.emptyText,
            textAlign: TextAlign.center,
            style: context.textStyles.bodyMedium.copyWith(
              color: context.palette.textSecondary,
            ),
          ),
        ),
      );
    }

    final int itemCount = widget.data.length + (widget.isLoadingMore ? 1 : 0);

    return Scrollbar(
      controller: _scrollController,

      thumbVisibility: true,

      interactive: true,

      child: ListView.separated(
        controller: _scrollController,

        padding: EdgeInsets.zero,

        physics: const ClampingScrollPhysics(),

        itemCount: itemCount,

        separatorBuilder: (context, index) {
          if (index >= widget.data.length - 1) {
            return const SizedBox.shrink();
          }

          return Divider(
            height: 1,
            thickness: 0.5,
            color: context.palette.border,
          );
        },

        itemBuilder: (context, index) {
          if (index >= widget.data.length) {
            return const SizedBox(
              height: 55,

              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,

                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }

          final T item = widget.data[index];

          return _buildDropdownItem(item);
        },
      ),
    );
  }

  Widget _buildDropdownItem(T item) {
    return Material(
      color: Colors.transparent,

      child: InkWell(
        onTap: () {
          _handleItemSelected(item);
        },

        child: SizedBox(
          width: double.infinity,

          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),

            child: widget.itemBuilder(context, item),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField() {
    return TextField(
      controller: _effectiveController,
      focusNode: _focusNode,

      onTapOutside: (event) {},

      enabled: widget.enabled,
      autofocus: widget.autofocus,
      onChanged: _handleTextChanged,

      cursorColor: context.palette.accent,

      style: context.textStyles.bodyMedium.copyWith(
        color: context.palette.textPrimary,
      ),

      decoration: InputDecoration(
        border: InputBorder.none,

        hintText: widget.hintText ?? '',

        hintStyle: context.textStyles.bodyMedium.copyWith(
          color: context.palette.textTertiary,
        ),

        contentPadding: AppSpacing.allSm,

        prefixIcon: widget.prefixIcon,

        suffixIcon:
            widget.suffixIcon ??
            Icon(Icons.keyboard_arrow_down, color: context.palette.textPrimary),
      ),
    );
  }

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

        Container(
          key: _fieldKey,

          width: Responsive.width(context, widget.width),

          decoration: BoxDecoration(
            color: context.palette.surface,
            borderRadius: context.shape.inputRadius,
            border: Border.all(color: context.palette.inputBorder),
          ),

          child: _buildTextField(),
        ),
      ],
    );
  }
}
