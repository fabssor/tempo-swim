import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/disciplines.dart';
import '../../domain/participants.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../generated/tempo/v1/heat.pb.dart';
import '../../generated/tempo/v1/participant.pb.dart';
import '../../theme/app_theme.dart';
import '../../widgets/layout.dart';
import '../../widgets/messages.dart';
import '../../domain/heats.dart';
import '../heats/heats_provider.dart';
import '../participants/participants_provider.dart';
import '../results/results_provider.dart';
import 'competition_provider.dart';
import 'discipline_dialog.dart';
import '../../l10n/l10n.dart';

/// Disciplines of a competition in running order; drag to reorder.
class DisciplinesTab extends ConsumerWidget {
  const DisciplinesTab({super.key, required this.competitionId, required this.setup});

  final Int64 competitionId;
  final CompetitionSetup setup;

  CompetitionNotifier _notifier(WidgetRef ref) => ref.read(competitionProvider(competitionId).notifier);

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final input = await showDialog<DisciplineInput>(
      context: context,
      builder: (_) => DisciplineDialog(
        // New disciplines usually run in the same pool: reuse the last lane count.
        initialLaneCount: setup.disciplines.lastOrNull?.laneCount ?? defaultLaneCount,
        existing: setup.disciplines,
      ),
    );
    if (input == null) return;
    try {
      await _notifier(ref)
          .addDiscipline(distanceM: input.distanceM, stroke: input.stroke, laneCount: input.laneCount);
    } catch (e) {
      if (context.mounted) showError(context, context.l10n.errorAddDiscipline, e);
    }
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, Discipline d, int registered) async {
    final input = await showDialog<DisciplineInput>(
      context: context,
      builder: (_) => DisciplineDialog(initial: d, existing: setup.disciplines),
    );
    if (input == null || !context.mounted) return;
    final l = context.l10n;
    final changedRace = input.distanceM != d.distanceM || input.stroke != d.stroke;
    final disciplines = [
      for (final x in setup.disciplines) x.id == d.id ? (x.deepCopy()..laneCount = input.laneCount) : x,
    ];
    final participants = ref.read(rosterProvider(competitionId)).value?.participants ?? const [];
    final heatsOf = ref.read(heatsProvider(competitionId)).value?.of ?? (_) => const <Heat>[];
    // Times stay with their race and their swimmers keep their lanes.
    if (_hasTimes(ref, d) && changedRace) {
      showError(context, l.errorSaveDiscipline, l.disciplineHasTimes);
      return;
    }
    final results = ref.read(resultsProvider(competitionId)).value;
    final stake = results == null
        ? const <Participant>[]
        : timesAtStake(
            before: setup.competition,
            participants: participants,
            disciplines: disciplines,
            heatsOf: heatsOf,
            hasTime: results.has,
          );
    if (stake.isNotEmpty) {
      showError(context, l.errorSaveDiscipline, l.timesKeptMessage(stake.map(fullName).join(', ')));
      return;
    }
    // What the change does to swimmers and heats: say so first.
    final newRace = registered > 0 && changedRace;
    final lost = lanesLost(
      competition: setup.competition,
      disciplines: disciplines,
      participants: participants,
      heatsOf: heatsOf,
    );
    if (newRace || lost > 0) {
      final ok = await confirm(
        context,
        title: l.disciplineChangeTitle,
        message: [
          if (newRace) l.disciplineChangeRace(registered),
          if (lost > 0) l.lanesLostMessage(lost),
        ].join(' '),
        action: l.actionSave,
        icon: Icons.edit_outlined,
      );
      if (!ok) return;
    }
    try {
      await _notifier(ref).updateDiscipline(d.id,
          distanceM: input.distanceM, stroke: input.stroke, laneCount: input.laneCount);
    } catch (e) {
      if (context.mounted) showError(context, context.l10n.errorSaveDiscipline, e);
    }
  }

  /// True if a swimmer has a time in [d].
  bool _hasTimes(WidgetRef ref, Discipline d) =>
      ref.read(resultsProvider(competitionId)).value?.all.keys.any((k) => k.$1 == d.id) ?? false;

  Future<void> _delete(BuildContext context, WidgetRef ref, Discipline d, int registered) async {
    final l = context.l10n;
    if (_hasTimes(ref, d)) {
      showError(context, l.errorDeleteDiscipline, l.disciplineHasTimes);
      return;
    }
    final ok = await confirm(context,
        title: l.disciplineDeleteTitle,
        message: registered > 0
            ? l.disciplineDeleteRegistered(disciplineName(l, d), registered)
            : l.disciplineDeleteMessage(disciplineName(l, d)),
        action: l.disciplineDeleteAction);
    if (!ok) return;
    try {
      await _notifier(ref).deleteDiscipline(d.id);
    } catch (e) {
      if (context.mounted) showError(context, l.errorDeleteDiscipline, e);
    }
  }

  Future<void> _move(BuildContext context, WidgetRef ref, int oldIndex, int newIndex) async {
    if (newIndex == oldIndex) return;
    try {
      await _notifier(ref).moveDiscipline(oldIndex, newIndex);
    } catch (e) {
      if (context.mounted) showError(context, context.l10n.errorReorder, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final disciplines = setup.disciplines;
    final l = context.l10n;
    // Once the competition runs, the disciplines are fixed.
    final locked = setup.competition.started;
    if (disciplines.isEmpty) {
      return EmptyState(
        icon: Icons.format_list_numbered,
        title: l.disciplinesEmptyTitle,
        message: l.disciplinesEmptyMessage,
        action: FilledButton.icon(
          onPressed: locked ? null : () => _add(context, ref),
          icon: const Icon(Icons.add),
          label: Text(l.disciplineAdd),
        ),
      );
    }

    // Unknown while the roster loads.
    final participants = ref.watch(rosterProvider(competitionId)).value?.participants ?? const [];
    // Loaded for the checks before a change, without rebuilding the list.
    ref.listen(heatsProvider(competitionId), (_, _) {});
    ref.listen(resultsProvider(competitionId), (_, _) {});
    return SectionPage(
      title: l.tabDisciplines,
      subtitle: l.disciplinesSubtitle(disciplines.length),
      actions: [
        FilledButton.icon(
          onPressed: locked ? null : () => _add(context, ref),
          icon: const Icon(Icons.add),
          label: Text(l.disciplineAdd),
        ),
      ],
      child: ReorderableListView.builder(
        buildDefaultDragHandles: false,
        header: locked
            ? Padding(
                padding: const EdgeInsets.only(bottom: Space.s),
                child: ContentWidth(
                  child: InlineMessage(l.setupLockedTitle, kind: MessageKind.info, detail: l.disciplinesLockedDetail),
                ),
              )
            : null,
        padding: pagePadding(context, top: Space.s),
        itemCount: disciplines.length,
        onReorderItem: (oldIndex, newIndex) => _move(context, ref, oldIndex, newIndex),
        itemBuilder: (context, index) {
          final d = disciplines[index];
          final registered = registrationCount(participants, d.id);
          return ContentWidth(
            key: ValueKey(d.id),
            child: Padding(
              padding: const EdgeInsets.only(bottom: Space.s),
              child: _DisciplineCard(
                discipline: d,
                registered: registered,
                index: index,
                count: disciplines.length,
                locked: locked,
                onEdit: () => _edit(context, ref, d, registered),
                onDelete: () => _delete(context, ref, d, registered),
                onMove: (to) => _move(context, ref, index, to),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DisciplineCard extends StatelessWidget {
  const _DisciplineCard({
    required this.discipline,
    required this.registered,
    required this.index,
    required this.count,
    required this.locked,
    required this.onEdit,
    required this.onDelete,
    required this.onMove,
  });

  final Discipline discipline;

  final int registered;
  final int index;
  final int count;

  /// The competition runs: nothing can be changed.
  final bool locked;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final void Function(int newIndex) onMove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final d = discipline;
    final l = context.l10n;
    final name = disciplineName(l, d);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        shape: const RoundedRectangleBorder(),
        contentPadding: const EdgeInsets.only(left: Space.m, right: Space.s),
        leading: Semantics(
          label: l.disciplinePosition(index + 1),
          excludeSemantics: true,
          child: CircleAvatar(
            backgroundColor: scheme.primaryContainer,
            foregroundColor: scheme.onPrimaryContainer,
            child: Text('${index + 1}',
                style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer, fontFeatures: tabularFigures)),
          ),
        ),
        title: Text(name, style: theme.textTheme.titleMedium),
        subtitle: Row(
          children: [
            ExcludeSemantics(child: Icon(Icons.view_week_outlined, size: 16, color: scheme.onSurfaceVariant)),
            const SizedBox(width: Space.xs),
            Text(l.disciplineLaneCount(d.laneCount),
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
            const SizedBox(width: Space.m),
            ExcludeSemantics(
                child: Icon(Icons.person_outline, size: 16, color: scheme.onSurfaceVariant)),
            const SizedBox(width: Space.xs),
            Text(l.disciplineRegistered(registered),
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant, fontFeatures: tabularFigures)),
          ],
        ),
        onTap: locked ? null : onEdit,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: l.editItem(name),
              icon: const Icon(Icons.edit_outlined),
              onPressed: locked ? null : onEdit,
            ),
            MenuAnchor(
              builder: (context, controller, _) => IconButton(
                tooltip: l.moreActionsFor(name),
                icon: const Icon(Icons.more_vert),
                onPressed: () => controller.isOpen ? controller.close() : controller.open(),
              ),
              menuChildren: [
                MenuItemButton(
                  leadingIcon: const Icon(Icons.arrow_upward),
                  onPressed: !locked && index > 0 ? () => onMove(index - 1) : null,
                  child: Text(l.moveUp),
                ),
                MenuItemButton(
                  leadingIcon: const Icon(Icons.arrow_downward),
                  onPressed: !locked && index < count - 1 ? () => onMove(index + 1) : null,
                  child: Text(l.moveDown),
                ),
                const Divider(),
                MenuItemButton(
                  leadingIcon: Icon(Icons.delete_outline, color: scheme.error),
                  onPressed: locked ? null : onDelete,
                  child: Text(locked ? l.disciplineDeleteLocked : l.deleteEllipsis),
                ),
              ],
            ),
            ReorderableDragStartListener(
              enabled: !locked,
              index: index,
              child: Tooltip(
                message: l.dragToReorder,
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: SizedBox.square(
                    dimension: 48,
                    child: Icon(Icons.drag_indicator, color: scheme.onSurfaceVariant),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
