import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import '../../theme/theme.dart';

class MainTable<T> extends StatelessWidget {
  const MainTable({
    super.key,
    required this.data,
    required this.columns,
    required this.cellsBuilder,
    this.onAdd,
    this.minwidth,
    this.columnSpace,
    this.onLoadMore,
  });

  final List<T> data;
  final List<DataColumn> columns;
  final List<DataCell> Function(T item, int index) cellsBuilder;
  final VoidCallback? onAdd;
  final double? minwidth;
  final double? columnSpace;
  final VoidCallback? onLoadMore;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final rowsPerPage = data.length < 50 ? 50 : data.length + 20;

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollUpdateNotification &&
            notification.metrics.axis == Axis.vertical) {
          final pixels = notification.metrics.pixels;
          final maxScroll = notification.metrics.maxScrollExtent;
          if (pixels >= maxScroll - 150) {
            onLoadMore?.call();
          }
        }
        return false;
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            boxShadow: palette.shadowLow,
            color: palette.surface,
            borderRadius: context.shape.smallRadius,
          ),
          child: PaginatedDataTable2(
            showCheckboxColumn: false,
            showFirstLastButtons: false,
            rowsPerPage: rowsPerPage,
            availableRowsPerPage: const [50],

            headingRowColor: WidgetStateProperty.resolveWith<Color?>((
              Set<WidgetState> states,
            ) {
              return palette.surfaceSunken;
            }),
            fixedCornerColor: palette.surfaceSunken,
            fixedColumnsColor: palette.surfaceSunken,
            renderEmptyRowsInTheEnd: false,
            autoRowsToHeight: true,
            headingTextStyle: context.textStyles.bodyMedium.copyWith(
              color: palette.textSecondary,
              inherit: true,
              fontWeight: FontWeight.w700,
            ),
            dataTextStyle: context.textStyles.bodySmall.copyWith(
              color: palette.textPrimary,
              inherit: true,
            ),
            minWidth: minwidth ?? 800,
            columnSpacing: columnSpace ?? 12,
            horizontalMargin: 12,
            columns: columns,
            source: AppDataTableSource<T>(
              data: data,
              cellsBuilder: cellsBuilder,
            ),
          ),
        ),
      ),
    );
  }
}

class AppDataTableSource<T> extends DataTableSource {
  final List<T> data;
  final List<DataCell> Function(T item, int index) cellsBuilder;

  AppDataTableSource({required this.data, required this.cellsBuilder});

  @override
  DataRow? getRow(int index) {
    if (index >= data.length) return null;
    return DataRow2(cells: cellsBuilder(data[index], index));
  }

  @override
  bool get isRowCountApproximate => false;
  @override
  int get rowCount => data.length;
  @override
  int get selectedRowCount => 0;
}
