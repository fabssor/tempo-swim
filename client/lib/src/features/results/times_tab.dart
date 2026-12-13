import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/heats.dart';
import '../../domain/participants.dart';
import '../../domain/results.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../generated/tempo/v1/participant.pb.dart';
import '../../generated/tempo/v1/result.pb.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/discipline_chips.dart';
import '../../widgets/layout.dart';
import '../../widgets/messages.dart';
import '../../widgets/swimmer_label.dart';
import '../competition/competition_provider.dart';
import '../heats/heats_provider.dart';
import '../participants/participants_provider.dart';
import 'result_field.dart';
import 'results_provider.dart';

/// Time entry per heat: a time or DNS, DNF, DSQ for every swimmer.
class TimesTab extends ConsumerStatefulWidget {
  const TimesTab({super.key, required this.competitionId, required this.setup});

  final Int64 competitionId;
  final CompetitionSetup setup;

  @override
  ConsumerState<TimesTab> createState() => _TimesTabState();
}

/// One input row: the lane (null: not in a heat) and its swimmer (null: free).
typedef _Row = ({int? lane, Participant? swimmer});

class _TimesTabState extends ConsumerState<TimesTab> {
  Int64? _disciplineId;

  final _focusNodes = <(Int64, Int64), FocusNode>{};

  /// Swimmers in the order of the fields on screen; Enter walks along it.
  final _order = <Int64>[];

  ResultsNotifier get _notifier => ref.read(resultsProvider(widget.competitionId).notifier);

  Discipline? get _discipline {
    final disciplines = widget.setup.disciplines;
    return disciplines.where((d) => d.id == _disciplineId).firstOrNull ?? disciplines.firstOrNull;
  }

  @override
  void dispose() {
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  FocusNode _focusNode(Int64 disciplineId, Int64 participantId) =>
      _focusNodes.putIfAbsent((disciplineId, participantId), FocusNode.new);

  void _focusNext(Int64 disciplineId, Int64 participantId) {
    final next = _order.indexOf(participantId) + 1;
    if (next < _order.length) {
      _focusNode(disciplineId, _order[next]).requestFocus();
    } else {
      _focusNode(disciplineId, participantId).unfocus();
    }
  }

  Future<bool> _save(Int64 disciplineId, Int64 participantId, ResultEntry? entry, {String reason = ''}) async {
    final errorAction = context.l10n.errorSaveResult;
    try {
      if (entry == null) {
        await _notifier.clear(disciplineId, participantId);
      } else {
        await _notifier.enter(disciplineId, participantId, entry, dsqReason: reason);
      }
      return true;
    } catch (e) {
      if (mounted) showError(context, errorAction, e);
      return false;
    }
  }

  Future<void> _disqualify(Discipline d, Participant p, Result? current) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _DsqDialog(name: fullName(p), reason: current?.dsqReason ?? ''),
    );
    if (reason == null || !mounted) return;
    await _save(d.id, p.id, (status: ResultStatus.RESULT_STATUS_DSQ, timeMs: 0), reason: reason);
  }

  @override
  Widget build(BuildContext context) {
    final heats = ref.watch(heatsProvider(widget.competitionId));
    final roster = ref.watch(rosterProvider(widget.competitionId));
    // Only whether the results are there: the rows, counts and chips watch
    // them themselves, so a new time does not rebuild the whole page.
    final resultsLoaded = ref.watch(resultsProvider(widget.competitionId)
        .select((r) => r.hasValue ? const AsyncData(true) : r.whenData((_) => true)));
    return SectionPage(
      title: context.l10n.tabTimes,
      subtitle: context.l10n.timesSubtitle,
      child: AsyncValueView(
        value: heats,
        onRetry: () => ref.invalidate(heatsProvider(widget.competitionId)),
        builder: (heats) => AsyncValueView(
          value: roster,
          onRetry: () => ref.invalidate(rosterProvider(widget.competitionId)),
          builder: (roster) => AsyncValueView(
            value: resultsLoaded,
            onRetry: () => ref.invalidate(resultsProvider(widget.competitionId)),
            builder: (_) => _content(heats, roster),
          ),
        ),
      ),
    );
  }

  Widget _content(CompetitionHeats heats, Roster roster) {
    final l = context.l10n;
    final discipline = _discipline;
    if (discipline == null || !roster.hasRegistrations) {
      return EmptyState(icon: Icons.timer_outlined, title: l.resultsNone, message: l.heatsNeedDisciplines);
    }

    final registered = roster.registeredFor(discipline.id);
    final disciplineHeats = heats.of(discipline.id);
    final unassigned = unassignedSwimmers(disciplineHeats, registered);
    final competition = widget.setup.competition;

    _order.clear();
    Widget card(String title, String? category, List<_Row> rows) {
      final swimmers = [for (final r in rows) ?r.swimmer];
      _order.addAll(swimmers.map((p) => p.id));
      return _EntryCard(
        title: title,
        category: category,
        progress: _progress(discipline.id, swimmers),
        rows: [for (final row in rows) _row(discipline, row, roster)],
      );
    }

    final cards = [
      for (final heat in disciplineHeats)
        card(
          l.heatLabel(heat.number),
          heatCategory(competition, heat).label(l),
          [
            for (var lane = 1; lane <= discipline.laneCount; lane++)
              (
                lane: lane,
                swimmer: switch (swimmerInLane(heat, lane)) {
                  null => null,
                  final id => roster.participant(id),
                },
              ),
          ],
        ),
      // Without heats, or left out of them: times can be entered all the same.
      if (unassigned.isNotEmpty)
        card(
          disciplineHeats.isEmpty ? l.timesRegistered : l.heatsUnassignedTitle,
          null,
          [for (final p in unassigned) (lane: null, swimmer: p)],
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: pagePadding(context, top: Space.s, bottom: Space.m),
          child: _chips(discipline.id, roster),
        ),
        Expanded(
          // Not a lazy list: Enter moves to fields further down.
          child: SingleChildScrollView(
            padding: pagePadding(context, top: 0),
            child: ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (registered.isEmpty) Text(l.heatsNotSeeded(0)),
                  for (final c in cards) Padding(padding: const EdgeInsets.only(bottom: Space.m), child: c),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Checked: every registered swimmer has a result.
  Widget _chips(Int64 selected, Roster roster) {
    final disciplines = widget.setup.disciplines;
    final registered = [for (final d in disciplines) roster.registeredFor(d.id)];
    return Consumer(
      builder: (context, ref, _) {
        // A character per discipline, '1' if complete: the chips are rebuilt
        // only when one of them changes.
        final complete = ref.watch(resultsProvider(widget.competitionId).select((r) => [
              for (final (i, d) in disciplines.indexed)
                registered[i].isNotEmpty && registered[i].every((p) => r.value?.has(p.id, d.id) ?? false) ? '1' : '0',
            ].join()));
        return DisciplineChips(
          disciplines: disciplines,
          selected: selected,
          checked: (d) => complete[disciplines.indexOf(d)] == '1',
          onSelected: (id) => setState(() => _disciplineId = id),
        );
      },
    );
  }

  /// How many of [swimmers] have a result.
  Widget _progress(Int64 disciplineId, List<Participant> swimmers) => Consumer(
        builder: (context, ref, _) {
          final entered = ref.watch(resultsProvider(widget.competitionId)
              .select((r) => swimmers.where((p) => r.value?.has(p.id, disciplineId) ?? false).length));
          final theme = Theme.of(context);
          return Text(
            context.l10n.timesEntered(entered, swimmers.length),
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontFeatures: tabularFigures),
          );
        },
      );

  /// Rebuilt only when its own swimmer's result changes.
  Widget _row(Discipline d, _Row row, Roster roster) {
    return Consumer(
      builder: (context, ref, _) {
        final theme = Theme.of(context);
        final l = context.l10n;
        final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
        final swimmer = row.swimmer;
        final result = swimmer == null
            ? null
            : ref.watch(resultsProvider(widget.competitionId).select((r) => r.value?.of(d.id, swimmer.id)));

        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.xs),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Text(row.lane?.toString() ?? '',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(fontFeatures: tabularFigures)),
                ),
                Expanded(
                  child: swimmer == null
                      ? Text(l.laneFree, style: muted)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SwimmerLabel(swimmer, roster),
                            if (result != null && result.dsqReason.isNotEmpty)
                              Text(result.dsqReason, style: muted?.copyWith(color: theme.colorScheme.error)),
                          ],
                        ),
                ),
                if (swimmer != null) ...[
                  SizedBox(
                    width: 130,
                    child: ResultField(
                      key: ValueKey((d.id, swimmer.id)),
                      result: result,
                      focusNode: _focusNode(d.id, swimmer.id),
                      label: l.resultFieldLabel(fullName(swimmer)),
                      onSave: (entry) => _save(d.id, swimmer.id, entry),
                      onSubmitted: () => _focusNext(d.id, swimmer.id),
                    ),
                  ),
                  _statusMenu(d, swimmer, result),
                ],
                const SizedBox(width: Space.s),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statusMenu(Discipline d, Participant p, Result? result) {
    final l = context.l10n;
    MenuItemButton status(String label, ResultStatus status) => MenuItemButton(
          onPressed: () => _save(d.id, p.id, (status: status, timeMs: 0)),
          child: Text(label),
        );
    return MenuAnchor(
      builder: (context, controller, _) => IconButton(
        tooltip: l.resultMenu(fullName(p)),
        icon: const Icon(Icons.more_vert),
        onPressed: () => controller.isOpen ? controller.close() : controller.open(),
      ),
      menuChildren: [
        status(l.statusDns, ResultStatus.RESULT_STATUS_DNS),
        status(l.statusDnf, ResultStatus.RESULT_STATUS_DNF),
        MenuItemButton(onPressed: () => _disqualify(d, p, result), child: Text(l.statusDsq)),
        MenuItemButton(
          onPressed: result == null ? null : () => _save(d.id, p.id, null),
          child: Text(l.resultClear),
        ),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.title, required this.category, required this.progress, required this.rows});

  final String title;
  final String? category;
  final Widget progress;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: scheme.surfaceContainerHigh,
            padding: const EdgeInsets.all(Space.m),
            child: Row(
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(width: Space.m),
                Expanded(child: Text(category ?? '', overflow: TextOverflow.ellipsis, style: muted)),
                progress,
              ],
            ),
          ),
          for (final (i, row) in rows.indexed) ...[if (i > 0) const Divider(height: 1), row],
        ],
      ),
    );
  }
}

/// Asks for the reason of a disqualification; pops it, or null on cancel.
class _DsqDialog extends StatefulWidget {
  const _DsqDialog({required this.name, required this.reason});

  final String name;
  final String reason;

  @override
  State<_DsqDialog> createState() => _DsqDialogState();
}

class _DsqDialogState extends State<_DsqDialog> {
  late final _reason = TextEditingController(text: widget.reason);

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_reason.text.trim());

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.dsqTitle(widget.name)),
      content: SizedBox(
        width: 420,
        child: TextField(
          controller: _reason,
          autofocus: true,
          maxLength: maxReasonLength,
          decoration: InputDecoration(labelText: l.dsqReason),
          onSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionCancel)),
        FilledButton(onPressed: _submit, child: Text(l.dsqAction)),
      ],
    );
  }
}
