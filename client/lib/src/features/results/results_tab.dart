import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/discipline_chips.dart';
import '../../widgets/layout.dart';
import '../../widgets/messages.dart';
import '../competition/competition_provider.dart';
import '../participants/participants_provider.dart';
import 'ranking_view.dart';
import 'results_provider.dart';
import 'scoreboard_page.dart';

/// Leaderboards per discipline and category, and overall.
class ResultsTab extends ConsumerStatefulWidget {
  const ResultsTab({super.key, required this.competitionId, required this.setup});

  final Int64 competitionId;
  final CompetitionSetup setup;

  @override
  ConsumerState<ResultsTab> createState() => _ResultsTabState();
}

class _ResultsTabState extends ConsumerState<ResultsTab> {
  Int64? _disciplineId;
  bool _overall = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final roster = ref.watch(rosterProvider(widget.competitionId));
    final results = ref.watch(resultsProvider(widget.competitionId));
    final disciplines = widget.setup.disciplines;
    final discipline =
        disciplines.where((d) => d.id == _disciplineId).firstOrNull ?? disciplines.firstOrNull;
    final selected = _overall ? null : discipline?.id;

    return SectionPage(
      title: l.tabResults,
      subtitle: l.resultsSubtitle,
      actions: [
        FilledButton.icon(
          onPressed: () => Navigator.of(context).push(ScoreboardPage.route(widget.competitionId)),
          icon: const Icon(Icons.tv),
          label: Text(l.scoreboardOpen),
        ),
      ],
      child: AsyncValueView(
        value: roster,
        onRetry: () => ref.invalidate(rosterProvider(widget.competitionId)),
        builder: (roster) => AsyncValueView(
          value: results,
          onRetry: () => ref.invalidate(resultsProvider(widget.competitionId)),
          builder: (results) {
            if (disciplines.isEmpty || !roster.hasRegistrations) {
              return EmptyState(
                  icon: Icons.emoji_events_outlined, title: l.resultsNone, message: l.heatsNeedDisciplines);
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: pagePadding(context, top: Space.s, bottom: Space.m),
                  child: DisciplineChips(
                    disciplines: disciplines,
                    selected: selected,
                    extraLabel: l.resultsOverall,
                    onSelected: (id) => setState(() {
                      _overall = id == null;
                      _disciplineId = id ?? _disciplineId;
                    }),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: pagePadding(context, top: 0),
                    child: ContentWidth(
                      child: RankingView(
                          setup: widget.setup, roster: roster, results: results, disciplineId: selected),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
