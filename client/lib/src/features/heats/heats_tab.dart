import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/disciplines.dart';
import '../../domain/heats.dart';
import '../../domain/participants.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../generated/tempo/v1/heat.pb.dart';
import '../../generated/tempo/v1/participant.pb.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/discipline_chips.dart';
import '../../widgets/lane_tile.dart';
import '../../widgets/layout.dart';
import '../../widgets/messages.dart';
import '../../widgets/swimmer_label.dart';
import '../competition/competition_provider.dart';
import '../competition/start_flow.dart';
import '../participants/participants_provider.dart';
import '../results/results_provider.dart';
import 'heats_provider.dart';

/// Heats and lanes per discipline: seeding, reseeding and manual editing.
///
/// A swimmer is moved by dragging them onto a lane, or by tapping them and
/// then a lane. A lane taken by another swimmer swaps the two.
class HeatsTab extends ConsumerStatefulWidget {
  const HeatsTab({super.key, required this.competitionId, required this.setup});

  final Int64 competitionId;
  final CompetitionSetup setup;

  @override
  ConsumerState<HeatsTab> createState() => _HeatsTabState();
}

class _HeatsTabState extends ConsumerState<HeatsTab> {
  static const _sidePanelWidth = 320.0;
  static const _wideLayout = 1000.0;
  static const _twoHeats = 840.0;

  Int64? _disciplineId;

  /// Swimmer picked by tapping; the next tapped lane receives them.
  Int64? _selected;

  bool _busy = false;

  /// Swimmers with a time keep their lane.
  CompetitionResults? _results;

  /// Once the competition runs, the heats are fixed.
  bool get _locked => widget.setup.competition.started;

  /// Names of the swimmers with a time who would lose their lane in [d] if
  /// its heats became [after]; null if none. The server refuses that.
  String? _timedLanesLost(Roster roster, Discipline d, List<Heat> before, List<Heat> after) {
    final lost = timedLanesLost(before, after, (id) => _results?.has(id, d.id) ?? false);
    if (lost.isEmpty) return null;
    return lost.map((id) => roster.participant(id)).nonNulls.map(fullName).join(', ');
  }

  HeatsNotifier get _notifier => ref.read(heatsProvider(widget.competitionId).notifier);

  Discipline? get _discipline {
    final disciplines = widget.setup.disciplines;
    return disciplines.where((d) => d.id == _disciplineId).firstOrNull ?? disciplines.firstOrNull;
  }

  Future<void> _run(String errorAction, Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) showError(context, errorAction, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _seed(Discipline d, {required bool reseed}) async {
    final l = context.l10n;
    if (reseed &&
        !await confirm(context,
            title: l.heatsReseedTitle(disciplineName(l, d)), message: l.heatsReseedMessage, action: l.heatsReseed)) {
      return;
    }
    setState(() => _selected = null);
    await _run(l.errorSeedHeats, () => _notifier.seed(d.id));
  }

  Future<void> _clear(Roster roster, Discipline d, List<Heat> heats) async {
    final l = context.l10n;
    if (_timedLanesLost(roster, d, heats, const []) case final names?) {
      showError(context, l.errorSaveHeats, l.timesKeptMessage(names));
      return;
    }
    if (!await confirm(context,
        title: l.heatsClearTitle(disciplineName(l, d)), message: l.heatsClearMessage, action: l.heatsClear)) {
      return;
    }
    setState(() => _selected = null);
    await _run(l.errorSaveHeats, () => _notifier.clear(d.id));
  }

  Future<void> _clearAll(Roster roster, CompetitionHeats all) async {
    final l = context.l10n;
    final names = [
      for (final d in widget.setup.disciplines) ?_timedLanesLost(roster, d, all.of(d.id), const []),
    ];
    if (names.isNotEmpty) {
      showError(context, l.errorSaveHeats, l.timesKeptMessage(names.join(', ')));
      return;
    }
    if (!await confirm(context, title: l.heatsClearAllTitle, message: l.heatsClearAllMessage, action: l.heatsClear)) {
      return;
    }
    setState(() => _selected = null);
    await _run(l.errorSaveHeats, _notifier.clearAll);
  }

  /// Validates like the server, then saves.
  Future<void> _save(Discipline d, List<Heat> heats, List<Participant> registered) async {
    final l = context.l10n;
    final competition = widget.setup.competition;
    final roster = ref.read(rosterProvider(widget.competitionId)).value;
    final before = ref.read(heatsProvider(widget.competitionId)).value?.of(d.id) ?? const <Heat>[];
    if (roster != null) {
      if (_timedLanesLost(roster, d, before, heats) case final names?) {
        showError(context, l.errorSaveHeats, l.timesKeptMessage(names));
        return;
      }
    }
    final error = validateHeats(
      l,
      heats,
      laneCount: d.laneCount,
      ageGroupCount: competition.ageGroups.length,
      registered: {for (final p in registered) p.id: categoryOf(competition, p)},
    );
    if (error != null) {
      showError(context, l.errorSaveHeats, error);
      return;
    }
    try {
      await _notifier.set(d.id, heats);
    } catch (e) {
      if (mounted) showError(context, l.errorSaveHeats, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final heats = ref.watch(heatsProvider(widget.competitionId));
    final roster = ref.watch(rosterProvider(widget.competitionId));
    _results = ref.watch(resultsProvider(widget.competitionId)).value;
    return AsyncValueView(
      value: heats,
      onRetry: () => ref.invalidate(heatsProvider(widget.competitionId)),
      builder: (heats) => AsyncValueView(
        value: roster,
        onRetry: () => ref.invalidate(rosterProvider(widget.competitionId)),
        builder: (roster) => _content(heats, roster),
      ),
    );
  }

  Widget _content(CompetitionHeats all, Roster roster) {
    final l = context.l10n;
    final discipline = _discipline;
    if (discipline == null || !roster.hasRegistrations) {
      return EmptyState(icon: Icons.pool_outlined, title: l.heatsEmptyTitle, message: l.heatsNeedDisciplines);
    }
    final heats = all.of(discipline.id);
    final registered = roster.registeredFor(discipline.id);
    final selected = _selected;
    final selectedSwimmer = selected == null ? null : roster.participant(selected);

    final theme = Theme.of(context);
    final unassignedSwimmers_ = unassignedSwimmers(heats, registered);
    final unassigned = _UnassignedPanel(
      swimmers: unassignedSwimmers_,
      competition: widget.setup.competition,
      roster: roster,
      selected: _selected,
      onTap: _locked ? null : (id) => setState(() => _selected = _selected == id ? null : id),
    );
    return SectionPage(
      title: l.tabHeats,
      subtitle: heats.isEmpty ? null : l.heatsSummary(heats.length, discipline.laneCount),
      actions: _actions(all, discipline, heats, registered, roster),
      notice: _locked ? SetupLockLine(competitionId: widget.competitionId) : null,
      child: Padding(
        padding: pagePadding(context, top: Space.s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DisciplineChips(
              disciplines: widget.setup.disciplines,
              selected: discipline.id,
              // Checked: swimmers are assigned.
              checked: (d) => all.of(d.id).any((h) => h.lanes.isNotEmpty),
              onSelected: (id) => setState(() {
                _disciplineId = id;
                _selected = null;
              }),
            ),
            // Instructions only while they can be followed.
            if (!_locked && heats.isNotEmpty) ...[
              const SizedBox(height: Space.s),
              Text(l.heatsSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
            if (selectedSwimmer != null) ...[
              const SizedBox(height: Space.s),
              _selectionBanner(selectedSwimmer),
            ],
            const SizedBox(height: Space.m),
            Expanded(
              child: LayoutBuilder(builder: (context, constraints) {
                final heatList = heats.isEmpty
                    ? EmptyState(
                        icon: Icons.shuffle,
                        title: l.heatsEmptyTitle,
                        message: l.heatsNotSeeded(registered.length),
                      )
                    : null;
                // Empty, the panel is one line above the heats; with swimmers
                // to place, it opens at the side.
                if (unassignedSwimmers_.isNotEmpty && constraints.maxWidth >= _wideLayout) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: heatList ?? _heatList(discipline, heats, registered, roster)),
                      const SizedBox(width: Space.m),
                      SizedBox(width: _sidePanelWidth, child: SingleChildScrollView(child: unassigned)),
                    ],
                  );
                }
                if (unassignedSwimmers_.isEmpty) {
                  return heatList ?? _heatList(discipline, heats, registered, roster, header: [unassigned, const SizedBox(height: Space.m)]);
                }
                return heatList ??
                    _heatList(discipline, heats, registered, roster,
                        footer: [const SizedBox(height: Space.m), unassigned]);
              }),
            ),
          ],
        ),
      ),
    );
  }

  /// The page's actions: seeding first, then changing the heats. While
  /// locked they stay where they are, disabled (ui-review 6.11).
  List<Widget> _actions(CompetitionHeats all, Discipline d, List<Heat> heats, List<Participant> registered, Roster roster) {
    final l = context.l10n;
    final competition = widget.setup.competition;
    final groupCount = competition.ageGroups.isEmpty ? 1 : competition.ageGroups.length;
    final categories = [
      for (var i = 0; i < groupCount; i++)
        for (final gender in const [Gender.GENDER_FEMALE, Gender.GENDER_MALE])
          Category(i, competition.ageGroups.isEmpty ? AgeGroup() : competition.ageGroups[i], gender),
    ];
    final enabled = !_busy && !_locked;
    if (heats.isEmpty) {
      return [
        // Also offered on a discipline without heats: clears the others.
        if (all.any) _clearMenu(all, d, heats, roster, enabled: enabled),
        FilledButton.icon(
          onPressed: !enabled || registered.isEmpty ? null : () => _seed(d, reseed: false),
          icon: const Icon(Icons.shuffle),
          label: BusyLabel(busy: _busy, label: l.heatsSeed),
        ),
      ];
    }
    return [
      _clearMenu(all, d, heats, roster, enabled: enabled),
      OutlinedButton.icon(
        onPressed: enabled ? () => _seed(d, reseed: true) : null,
        icon: const Icon(Icons.shuffle),
        label: BusyLabel(busy: _busy, label: l.heatsReseed),
      ),
      MenuAnchor(
        builder: (context, controller, _) => FilledButton.icon(
          onPressed: enabled ? () => controller.isOpen ? controller.close() : controller.open() : null,
          icon: const Icon(Icons.add),
          label: Text(l.heatsAddHeat),
        ),
        menuChildren: [
          for (final c in categories)
            MenuItemButton(
              onPressed: () => _save(d, addHeat(heats, c), registered),
              child: Text(c.label(l)),
            ),
        ],
      ),
    ];
  }

  Widget _clearMenu(CompetitionHeats all, Discipline d, List<Heat> heats, Roster roster, {required bool enabled}) {
    final l = context.l10n;
    return MenuAnchor(
      builder: (context, controller, _) => TextButton.icon(
        onPressed: enabled ? () => controller.isOpen ? controller.close() : controller.open() : null,
        icon: const Icon(Icons.delete_outline),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [Text(l.heatsClear), const Icon(Icons.arrow_drop_down)],
        ),
      ),
      menuChildren: [
        MenuItemButton(
          onPressed: heats.isEmpty ? null : () => _clear(roster, d, heats),
          child: Text(l.heatsClearThis),
        ),
        MenuItemButton(onPressed: () => _clearAll(roster, all), child: Text(l.heatsClearEvery)),
      ],
    );
  }

  Widget _selectionBanner(Participant swimmer) {
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.xs),
      decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Icon(Icons.touch_app_outlined, color: scheme.onSecondaryContainer),
          const SizedBox(width: Space.m),
          Expanded(
            child: Text(l.heatsSelected(fullName(swimmer)),
                style: TextStyle(color: scheme.onSecondaryContainer)),
          ),
          TextButton(onPressed: () => setState(() => _selected = null), child: Text(l.actionCancel)),
        ],
      ),
    );
  }

  Widget _heatList(Discipline d, List<Heat> heats, List<Participant> registered, Roster roster,
      {List<Widget> header = const [], List<Widget> footer = const []}) {
    final competition = widget.setup.competition;
    final selected = _selected;
    final selectedCategory = selected == null
        ? null
        : registered.where((p) => p.id == selected).map((p) => categoryOf(competition, p)).firstOrNull;

    void place(Int64 participantId, int heatIndex, int lane) {
      setState(() => _selected = null);
      _save(d, placeSwimmer(heats, participantId, heatIndex: heatIndex, lane: lane), registered);
    }

    bool fits(Int64 participantId, Heat heat) {
      final p = registered.where((p) => p.id == participantId).firstOrNull;
      final category = p == null ? null : categoryOf(competition, p);
      return category != null && heatHasCategory(heat, category);
    }

    Widget card(int h) => _HeatCard(
          heat: heats[h],
          category: heatCategory(competition, heats[h]),
          laneCount: d.laneCount,
          roster: roster,
          selected: selected,
          isTarget: selectedCategory != null && heatHasCategory(heats[h], selectedCategory),
          locked: _locked,
          hasTime: (id) => _results?.has(id, d.id) ?? false,
          accepts: (id) => fits(id, heats[h]),
          onTapLane: (lane) {
            final occupant = swimmerInLane(heats[h], lane);
            if (selected != null && selected == occupant) {
              setState(() => _selected = null);
            } else if (selected != null && fits(selected, heats[h])) {
              place(selected, h, lane);
            } else if (occupant != null) {
              setState(() => _selected = occupant);
            }
          },
          onDrop: (id, lane) => place(id, h, lane),
          onRemove: (id) {
            setState(() => _selected = null);
            _save(d, removeSwimmer(heats, id), registered);
          },
          onDelete: heats[h].lanes.isEmpty && !_locked ? () => _save(d, removeHeat(heats, h), registered) : null,
        );

    // Two heats side by side where there is room.
    return LayoutBuilder(builder: (context, box) {
      final perRow = box.maxWidth >= _twoHeats ? 2 : 1;
      return ListView(
        children: [
          ...header,
          for (var h = 0; h < heats.length; h += perRow)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.m),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = h; i < h + perRow; i++) ...[
                    if (i > h) const SizedBox(width: Space.m),
                    Expanded(child: i < heats.length ? card(i) : const SizedBox()),
                  ],
                ],
              ),
            ),
          ...footer,
        ],
      );
    });
  }
}

/// One heat: a row per lane, each a drop target.
class _HeatCard extends StatelessWidget {
  const _HeatCard({
    required this.heat,
    required this.category,
    required this.laneCount,
    required this.roster,
    required this.selected,
    required this.isTarget,
    required this.locked,
    required this.hasTime,
    required this.accepts,
    required this.onTapLane,
    required this.onDrop,
    required this.onRemove,
    required this.onDelete,
  });

  final Heat heat;
  final Category category;
  final int laneCount;
  final Roster roster;
  final Int64? selected;

  /// The selected swimmer may be placed in this heat.
  final bool isTarget;

  /// The competition runs: nothing can be moved.
  final bool locked;

  /// A swimmer with a time in the discipline keeps a lane.
  final bool Function(Int64 participantId) hasTime;
  final bool Function(Int64 participantId) accepts;
  final void Function(int lane) onTapLane;
  final void Function(Int64 participantId, int lane) onDrop;
  final void Function(Int64 participantId) onRemove;

  /// Null unless the heat is empty.
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = context.l10n;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: isTarget
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), side: BorderSide(color: scheme.primary, width: 2))
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(Space.m, Space.s, Space.s, Space.xs),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: scheme.outlineVariant))),
            child: Row(
              children: [
                Text(l.heatLabel(heat.number), style: theme.textTheme.titleLarge),
                const SizedBox(width: Space.m),
                Expanded(
                  child: Text(category.label(l),
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                ),
                Text(l.heatOccupancy(heat.lanes.length, laneCount),
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant, fontFeatures: tabularFigures)),
                if (onDelete != null)
                  IconButton(tooltip: l.heatDelete, icon: const Icon(Icons.delete_outline), onPressed: onDelete)
                else
                  const SizedBox(width: Space.s),
              ],
            ),
          ),
          for (var lane = 1; lane <= laneCount; lane++) ...[
            if (lane > 1) const Divider(height: 1),
            _laneRow(context, lane),
          ],
        ],
      ),
    );
  }

  Widget _laneRow(BuildContext context, int lane) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = context.l10n;
    final occupantId = swimmerInLane(heat, lane);
    final occupant = occupantId == null ? null : roster.participant(occupantId);
    final isSelected = occupantId != null && occupantId == selected;
    final muted = theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    return DragTarget<Int64>(
      onWillAcceptWithDetails: (details) => !locked && details.data != occupantId && accepts(details.data),
      onAcceptWithDetails: (details) => onDrop(details.data, lane),
      builder: (context, candidates, _) {
        final hovering = candidates.isNotEmpty;
        return Semantics(
          button: true,
          label: l.laneSemantic(lane, occupant == null ? l.laneFree : fullName(occupant)),
          excludeSemantics: true,
          child: Material(
            color: hovering
                ? scheme.primaryContainer
                : isSelected
                    ? scheme.secondaryContainer
                    : Colors.transparent,
            child: InkWell(
              onTap: locked ? null : () => onTapLane(lane),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    SizedBox(width: 52, child: Center(child: LaneTile(lane, size: 28))),
                    Expanded(
                      child: occupant == null
                          ? Text(occupantId == null ? l.laneFree : '#$occupantId', style: muted)
                          : locked
                          ? SwimmerLabel(occupant, roster)
                          : Draggable<Int64>(
                              data: occupant.id,
                              feedback: _DragFeedback(participant: occupant),
                              childWhenDragging: Opacity(opacity: 0.4, child: SwimmerLabel(occupant, roster)),
                              child: SwimmerLabel(occupant, roster),
                            ),
                    ),
                    if (occupantId != null && !locked && !hasTime(occupantId))
                      // Visible (tablets have no hover), but quiet.
                      IconButton(
                        tooltip: l.heatsRemoveSwimmer,
                        color: scheme.onSurfaceVariant,
                        iconSize: 20,
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => onRemove(occupantId),
                      ),
                    const SizedBox(width: Space.s),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Swimmers registered for the discipline but in no heat, by category.
class _UnassignedPanel extends StatelessWidget {
  const _UnassignedPanel({
    required this.swimmers,
    required this.competition,
    required this.roster,
    required this.selected,
    required this.onTap,
  });

  final List<Participant> swimmers;
  final Competition competition;
  final Roster roster;
  final Int64? selected;

  /// Null while the heats are locked.
  final void Function(Int64 participantId)? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = context.l10n;

    final byCategory = groupByCategory(competition, swimmers);
    final title = Text('${l.heatsUnassignedTitle} (${swimmers.length})', style: theme.textTheme.titleMedium);

    // Nobody to place: one quiet line.
    if (swimmers.isEmpty) {
      return Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.s + Space.xs),
          child: Wrap(
            spacing: Space.m,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              title,
              Text(l.heatsUnassignedNone, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
            ],
          ),
        ),
      );
    }
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(Space.m),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: scheme.outlineVariant))),
            child: title,
          ),
          for (final MapEntry(key: category, value: group) in byCategory.entries) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.m, Space.m, Space.m, Space.xs),
              child: Text(
                category?.label(l) ?? l.heatsNoCategory,
                style: theme.textTheme.labelLarge?.copyWith(color: category == null ? scheme.error : scheme.primary),
              ),
            ),
            for (final p in group)
              category == null || onTap == null
                  ? ListTile(dense: true, enabled: category != null, title: SwimmerLabel(p, roster))
                  : Material(
                      color: p.id == selected ? scheme.secondaryContainer : Colors.transparent,
                      child: InkWell(
                        onTap: () => onTap!(p.id),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.s),
                          child: Draggable<Int64>(
                            data: p.id,
                            feedback: _DragFeedback(participant: p),
                            childWhenDragging: Opacity(opacity: 0.4, child: SwimmerLabel(p, roster)),
                            child: SwimmerLabel(p, roster),
                          ),
                        ),
                      ),
                    ),
          ],
          const SizedBox(height: Space.s),
        ],
      ),
    );
  }
}

class _DragFeedback extends StatelessWidget {
  const _DragFeedback({required this.participant});

  final Participant participant;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(8),
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.s),
        child: Text(participantName(participant), style: TextStyle(color: scheme.onPrimaryContainer)),
      ),
    );
  }
}
