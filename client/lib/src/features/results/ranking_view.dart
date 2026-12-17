import 'package:fixnum/fixnum.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/participants.dart';
import '../../domain/results.dart';
import '../../generated/tempo/v1/participant.pb.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../widgets/time_text.dart';
import '../competition/competition_provider.dart';
import '../participants/participants_provider.dart';
import 'results_provider.dart';

/// The rankings of one discipline, or overall, as one card per category.
/// Used by the results page and the scoreboard.
class RankingView extends StatelessWidget {
  const RankingView({
    super.key,
    required this.setup,
    required this.roster,
    required this.results,
    required this.disciplineId,
    this.showPending = true,
  });

  final CompetitionSetup setup;
  final Roster roster;
  final CompetitionResults results;

  /// Null: the overall ranking.
  final Int64? disciplineId;

  /// Also list swimmers for whom nothing is entered yet.
  final bool showPending;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cards = disciplineId == null ? _overall(context) : _discipline(context, disciplineId!);
    if (cards.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(Space.xl),
        child: Text(l.resultsNone, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final card in cards) Padding(padding: const EdgeInsets.only(bottom: Space.m), child: card),
      ],
    );
  }

  List<Widget> _discipline(BuildContext context, Int64 disciplineId) {
    final scheme = Theme.of(context).colorScheme;
    final rankings = rankDiscipline(setup.competition, disciplineId, roster.participants, results.all);
    final cards = <Widget>[];
    for (final ranking in rankings) {
      final rows = [
        for (final row in ranking.rows)
          if (showPending || row.result != null) row,
      ];
      if (rows.isEmpty) continue;
      cards.add(_card(context, ranking.category, [
        for (final row in rows)
          _line(
            context,
            rank: row.rank,
            swimmer: row.participant,
            detail: row.result?.dsqReason ?? '',
            value: row.result == null ? '–' : resultText(row.result!),
            valueColor: row.rank == null ? scheme.onSurfaceVariant : null,
          ),
      ]));
    }
    return cards;
  }

  List<Widget> _overall(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    if (setup.disciplines.isEmpty) return const [];
    final rankings = rankOverall(setup.competition, setup.disciplines, roster.participants, results.all);
    final cards = <Widget>[];
    for (final ranking in rankings) {
      final rows = [
        for (final row in ranking.rows)
          if (showPending || row.results.any((r) => r != null)) row,
      ];
      if (rows.isEmpty) continue;
      cards.add(_card(context, ranking.category, [
        for (final row in rows)
          _line(
            context,
            rank: row.rank,
            swimmer: row.participant,
            // The single results, in running order.
            detail: row.results.map((r) => r == null ? '–' : resultText(r)).join('  ·  '),
            value: row.totalMs == null
                ? '–'
                : row.complete
                    ? formatTime(row.totalMs!)
                    : '${formatTime(row.totalMs!)}  ${l.resultsDoneOf(row.done, row.results.length)}',
            valueColor: row.complete ? null : scheme.onSurfaceVariant,
          ),
      ]));
    }
    return cards;
  }

  Widget _card(BuildContext context, Category? category, List<Widget> lines) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: scheme.surfaceContainerHigh,
            padding: const EdgeInsets.all(Space.m),
            child: Semantics(
              header: true,
              child: Text(category?.label(context.l10n) ?? context.l10n.resultsNoCategory,
                  style: theme.textTheme.titleMedium),
            ),
          ),
          for (final (i, line) in lines.indexed) ...[if (i > 0) const Divider(height: 1), line],
        ],
      ),
    );
  }

  Widget _line(BuildContext context,
      {required int? rank,
      required Participant swimmer,
      required String detail,
      required String value,
      Color? valueColor}) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontFeatures: tabularFigures);
    final club = roster.club(swimmer.clubId)?.name;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.s),
        child: Row(
          children: [
            SizedBox(
              // Grows with the text on the scoreboard.
              width: MediaQuery.textScalerOf(context).scale(56),
              child: Text(rank?.toString() ?? '',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(fontFeatures: tabularFigures)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(participantName(swimmer), style: theme.textTheme.bodyLarge),
                  Text(['${swimmer.birthYear}', ?club].join(' · '), style: muted),
                  if (detail.isNotEmpty) Text(detail, style: muted),
                ],
              ),
            ),
            const SizedBox(width: Space.m),
            TimeText(value, size: theme.textTheme.titleLarge!.fontSize!, color: valueColor),
            const SizedBox(width: Space.m),
          ],
        ),
      ),
    );
  }
}
