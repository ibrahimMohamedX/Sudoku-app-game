import 'package:flutter/material.dart';
import '../../theme/theme.dart';

class ColumnConfig<T> {
  final Widget title;
  final Widget Function(T item, int index) cellBuilder;
  final int flex;
  final bool isCenter;
  final double? width;

  const ColumnConfig({
    required this.title,
    required this.cellBuilder,
    this.flex = 1,
    this.width,
    this.isCenter = true,
  });
}

class InfiniteScrollTable<T> extends StatefulWidget {
  final List<T> data;
  final List<ColumnConfig<T>> columns;
  final VoidCallback? onLoadMore;
  final double? minWidth;
  final bool isLoading;

  final Widget? header;
  final bool withVScrol;

  const InfiniteScrollTable({
    super.key,
    required this.data,
    required this.columns,
    this.onLoadMore,
    this.minWidth,
    this.isLoading = false,
    this.header,
    this.withVScrol = true,
  });

  @override
  State<InfiniteScrollTable<T>> createState() => InfiniteScrollTableState<T>();
}

class InfiniteScrollTableState<T> extends State<InfiniteScrollTable<T>> {
  late ScrollController _verticalController;
  late ScrollController _horizontalController;

  @override
  void initState() {
    super.initState();
    _verticalController = ScrollController();
    _horizontalController = ScrollController();
    _verticalController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (_verticalController.position.pixels >=
        _verticalController.position.maxScrollExtent - 200) {
      if (!widget.isLoading && widget.onLoadMore != null) {
        widget.onLoadMore!();
      }
    }
  }

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        boxShadow: palette.shadowLow,
        color: palette.surface,
        borderRadius: context.shape.smallRadius,
      ),
      child: ClipRRect(
        borderRadius: context.shape.smallRadius,
        child: SingleChildScrollView(
          controller: _verticalController,
          physics: widget.withVScrol
              ? const AlwaysScrollableScrollPhysics()
              : const NeverScrollableScrollPhysics(),
          child: SingleChildScrollView(
            controller: _horizontalController,
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: widget.minWidth ?? 0),
              child: IntrinsicWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.header != null) widget.header!,

                    Table(
                      defaultVerticalAlignment:
                          TableCellVerticalAlignment.middle,
                      border: TableBorder(
                        horizontalInside: BorderSide(
                          color: palette.border,
                          width: 0.5,
                        ),
                      ),
                      columnWidths: {
                        for (int i = 0; i < widget.columns.length; i++)
                          i: widget.columns[i].width != null
                              ? FixedColumnWidth(widget.columns[i].width!)
                              : const IntrinsicColumnWidth(),
                      },
                      children: [
                        TableRow(
                          decoration: BoxDecoration(
                            color: palette.surfaceSunken,
                          ),
                          children: widget.columns.map((col) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 14,
                              ),
                              child: DefaultTextStyle(
                                style: context.textStyles.bodyMedium.copyWith(
                                  color: palette.textSecondary,
                                  fontWeight: FontWeight.w700,
                                ),
                                child: col.isCenter
                                    ? Center(child: col.title)
                                    : col.title,
                              ),
                            );
                          }).toList(),
                        ),

                        ...widget.data.asMap().entries.map((entry) {
                          final int index = entry.key;
                          final T item = entry.value;
                          final bool isOdd = index % 2 == 1;

                          return TableRow(
                            decoration: BoxDecoration(
                              color: isOdd
                                  ? palette.surfaceSunken.withValues(alpha: 0.5)
                                  : palette.surface,
                            ),
                            children: widget.columns.map((col) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                child: DefaultTextStyle(
                                  style: context.textStyles.bodySmall.copyWith(
                                    color: palette.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  child: col.isCenter
                                      ? Center(
                                          child: col.cellBuilder(item, index),
                                        )
                                      : col.cellBuilder(item, index),
                                ),
                              );
                            }).toList(),
                          );
                        }),
                      ],
                    ),

                    if (widget.isLoading)
                      const Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
