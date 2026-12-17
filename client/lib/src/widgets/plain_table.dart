import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// A column of a [PlainTable].
@immutable
class PlainColumn {
  const PlainColumn(this.label, {this.width, this.flex = 1, this.minWidth = 120, this.end = false, this.tooltip});

  final String label;

  /// A fixed width; without it the column takes a [flex] share of the rest.
  final double? width;
  final int flex;

  /// The least width of a flexible column: below it the table scrolls sideways.
  final double minWidth;

  /// Aligned to the end, like times and numbers.
  final bool end;

  /// Explains a shortened [label].
  final String? tooltip;

  double get _least => width ?? minWidth;
}

/// A line of a [PlainTable]: one cell per column, or a heading over a group of rows.
@immutable
class PlainRow {
  const PlainRow(this.cells, {this.onTap, this.merge = true}) : heading = null;

  /// A group heading, from the second column on.
  const PlainRow.heading(String this.heading)
      : cells = const [],
        onTap = null,
        merge = false;

  final List<Widget> cells;
  final String? heading;
  final VoidCallback? onTap;

  /// Read as one item by screen readers; off for rows with a button of their own.
  final bool merge;
}

/// A table for data that is a table (ui-review 5.3): a line of column labels,
/// rows of at least [rowHeight] with a hairline between them, no frame of its
/// own (it sits in a panel). Scrolls sideways when the columns do not fit.
class PlainTable extends StatelessWidget {
  const PlainTable({super.key, required this.columns, required this.rows, this.rowHeight = 44});

  final List<PlainColumn> columns;
  final List<PlainRow> rows;
  final double rowHeight;

  static const _gap = Space.m;

  double get _leastWidth => columns.fold<double>(0, (sum, c) => sum + c._least) + _gap * (columns.length + 1);

  /// One line of cells laid out like the [columns] of a table; for lists
  /// that build their rows themselves (e.g. reorderable ones).
  static Widget line(BuildContext context, List<PlainColumn> columns, List<Widget> cells,
      {double height = 44, bool last = false}) {
    final rule = BorderSide(color: Theme.of(context).colorScheme.outlineVariant);
    return Container(
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsets.symmetric(horizontal: _gap),
      decoration: BoxDecoration(border: last ? null : Border(bottom: rule)),
      child: Row(
        children: [
          for (final (i, column) in columns.indexed) ...[
            if (i > 0) const SizedBox(width: _gap),
            _sized(
              column,
              Align(
                alignment: column.end ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                child: i < cells.length ? cells[i] : null,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The line of column labels.
  static Widget header(BuildContext context, List<PlainColumn> columns) {
    final theme = Theme.of(context);
    final label = theme.textTheme.labelMedium!.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return line(context, columns, height: 36, [
      for (final column in columns)
        if (column.tooltip case final tooltip?)
          Tooltip(
            message: tooltip,
            child: Text(column.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: label),
          )
        else
          Text(column.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: label),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final rule = BorderSide(color: scheme.outlineVariant);
    Widget cellLine(List<Widget> cells, {bool last = false}) =>
        line(context, columns, cells, height: rowHeight, last: last);

    final table = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header(context, columns),
        for (final (i, row) in rows.indexed)
          if (row.heading case final heading?)
            Container(
              constraints: const BoxConstraints(minHeight: 36),
              padding: EdgeInsetsDirectional.only(
                  start: _gap + (columns.first.width == null ? 0 : columns.first.width! + _gap), end: _gap),
              alignment: AlignmentDirectional.bottomStart,
              decoration: BoxDecoration(border: Border(bottom: rule)),
              child: Padding(
                padding: const EdgeInsets.only(bottom: Space.xs, top: Space.s),
                child: Semantics(
                  header: true,
                  child: Text(heading, style: theme.textTheme.labelLarge!.copyWith(color: scheme.onSurfaceVariant)),
                ),
              ),
            )
          else
            _merged(
              row.merge,
              row.onTap == null
                  ? cellLine(row.cells, last: i == rows.length - 1)
                  : InkWell(onTap: row.onTap, child: cellLine(row.cells, last: i == rows.length - 1)),
            ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth >= _leastWidth
          ? table
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(width: _leastWidth, child: table),
            ),
    );
  }

  static Widget _merged(bool merge, Widget child) => merge ? MergeSemantics(child: child) : child;

  static Widget _sized(PlainColumn column, Widget child) => column.width != null
      ? SizedBox(width: column.width, child: child)
      : Expanded(flex: column.flex, child: child);
}
