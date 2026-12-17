import 'package:fixnum/fixnum.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/disciplines.dart';
import '../../domain/participants.dart';
import '../../domain/results.dart';
import '../../generated/tempo/v1/participant.pb.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../widgets/plain_table.dart';
import '../../widgets/time_text.dart';
import '../competition/competition_provider.dart';
import '../participants/participants_provider.dart';
import 'results_provider.dart';

/// The rankings of one discipline, or overall: a table per category
/// (ui-review 6.5). Swimmers without a result yet are listed too, without a
/// place.
class RankingView extends StatelessWidget {
  const RankingView({
    super.key,
    required this.setup,
    required this.roster,
    required this.results,
    required this.disciplineId,
  });

  final CompetitionSetup setup;
  final Roster roster;
  final CompetitionResults results;

  /// Null: the overall ranking.
  final Int64? disciplineId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final panels = disciplineId == null ? _overall(context) : _discipline(context, disciplineId!);
    if (panels.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(Space.xl),
        child: Text(l.resultsNone, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final panel in panels) Padding(padding: const EdgeInsets.only(bottom: Space.l), child: panel),
      ],
    );
  }

  List<Widget> _discipline(BuildContext context, Int64 disciplineId) {
    final l = context.l10n;
    final columns = [
      ..._swimmerColumns(context),
      PlainColumn(l.columnBorn, width: 72, end: true),
      PlainColumn(l.columnTime, width: 104, end: true),
      PlainColumn(l.columnGap, width: 88, end: true),
    ];
    return [
      for (final ranking in rankDiscipline(setup.competition, disciplineId, roster.participants, results.all))
        if (ranking.rows.isNotEmpty)
          _panel(
            context,
            ranking.category,
            PlainTable(columns: columns, rows: [
              for (final row in ranking.rows)
                PlainRow([
                  ..._swimmerCells(context, row.rank, row.participant, note: row.result?.dsqReason),
                  Text('${row.participant.birthYear}', style: _detail(context)),
                  TimeText.result(row.result),
                  if (row.gapMs case final gap?) TimeText(formatGap(gap), size: TimeText.smallSize, tone: TimeTone.muted),
                ]),
            ]),
          ),
    ];
  }

  List<Widget> _overall(BuildContext context) {
    final l = context.l10n;
    final disciplines = setup.disciplines;
    if (disciplines.isEmpty) return const [];
    final columns = [
      ..._swimmerColumns(context),
      for (final d in disciplines)
        PlainColumn(disciplineShortName(l, d), width: 72, end: true, tooltip: disciplineName(l, d)),
      PlainColumn(l.columnTotal, width: 104, end: true),
      // The gap, or how many disciplines a running total adds up ("2 of 3").
      const PlainColumn('', width: 88, end: true),
    ];
    final panels = <Widget>[];
    for (final ranking in rankOverall(setup.competition, disciplines, roster.participants, results.all)) {
      if (ranking.rows.isEmpty) continue;
      // Ranked first, then by the number of disciplines missing, then DNS, DNF or DSQ.
      String? group;
      final rows = <PlainRow>[];
      for (final row in ranking.rows) {
        final rowGroup = row.complete ? null : (row.out ? l.resultsOut : l.resultsMissing(row.missing));
        if (rowGroup != null && rowGroup != group) rows.add(PlainRow.heading(rowGroup));
        group = rowGroup;
        rows.add(PlainRow([
          ..._swimmerCells(context, row.rank, row.participant),
          for (final result in row.results) TimeText.result(result, size: TimeText.smallSize),
          if (row.totalMs case final total?)
            TimeText(formatTime(total), tone: row.complete ? TimeTone.normal : TimeTone.muted)
          else
            const SizedBox(),
          if (row.gapMs case final gap?)
            TimeText(formatGap(gap), size: TimeText.smallSize, tone: TimeTone.muted)
          else if (!row.complete && !row.out)
            // A running total: how many of the disciplines it adds up.
            Text(l.resultsDoneOf(row.done, row.results.length), style: _detail(context)),
        ]));
      }
      panels.add(_panel(context, ranking.category, PlainTable(columns: columns, rows: rows)));
    }
    return panels;
  }

  List<PlainColumn> _swimmerColumns(BuildContext context) {
    final l = context.l10n;
    return [
      PlainColumn(l.columnPlace, width: 48, end: true),
      PlainColumn(l.columnName, flex: 3, minWidth: 180),
      PlainColumn(l.columnClub, flex: 2, minWidth: 120),
    ];
  }

  /// Place, name (with a note such as the reason of a DSQ) and club.
  List<Widget> _swimmerCells(BuildContext context, int? rank, Participant swimmer, {String? note}) {
    final theme = Theme.of(context);
    final name = Text(participantName(swimmer),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w500));
    return [
      Text(rank?.toString() ?? '', style: TimeText.style(context)),
      if (note == null || note.isEmpty)
        name
      else
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [name, Text(note, style: theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurfaceVariant))],
          ),
        ),
      Text(roster.club(swimmer.clubId)?.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: _detail(context)),
    ];
  }

  TextStyle _detail(BuildContext context) {
    final theme = Theme.of(context);
    return theme.textTheme.bodyMedium!.copyWith(color: theme.colorScheme.onSurfaceVariant, fontFeatures: tabularFigures);
  }

  /// A panel with the category as a plain heading.
  Widget _panel(BuildContext context, Category? category, PlainTable table) {
    final l = context.l10n;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.m, Space.m, Space.m, Space.s),
            child: Semantics(
              header: true,
              child: Text(category?.label(l) ?? l.resultsNoCategory, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          table,
        ],
      ),
    );
  }
}
