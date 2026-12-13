import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/disciplines.dart';
import '../../domain/participants.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../theme/app_theme.dart';
import '../../widgets/layout.dart';
import '../../widgets/messages.dart';
import '../participants/participants_provider.dart';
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
      builder: (_) => DisciplineDialog(initial: d, existing: setup.disciplines, registered: registered),
    );
    if (input == null) return;
    try {
      await _notifier(ref).updateDiscipline(d.id,
          distanceM: input.distanceM, stroke: input.stroke, laneCount: input.laneCount);
    } catch (e) {
      if (context.mounted) showError(context, context.l10n.errorSaveDiscipline, e);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Discipline d) async {
    final l = context.l10n;
    final ok = await confirm(context,
        title: l.disciplineDeleteTitle,
        message: l.disciplineDeleteMessage(disciplineName(l, d)),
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
    if (disciplines.isEmpty) {
      return EmptyState(
        icon: Icons.format_list_numbered,
        title: l.disciplinesEmptyTitle,
        message: l.disciplinesEmptyMessage,
        action: FilledButton.icon(
          onPressed: () => _add(context, ref),
          icon: const Icon(Icons.add),
          label: Text(l.disciplineAdd),
        ),
      );
    }

    // Unknown while the roster loads; the server enforces the lock anyway.
    final participants = ref.watch(rosterProvider(competitionId)).value?.participants ?? const [];
    final padding = pagePadding(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-discipline',
        onPressed: () => _add(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l.disciplineAdd),
      ),
      body: ReorderableListView.builder(
        buildDefaultDragHandles: false,
        // Bottom padding keeps the last entry clear of the button.
        padding: padding.copyWith(bottom: 96),
        header: ContentWidth(
          child: SectionHeader(
            l.disciplinesRunningOrder,
            subtitle: l.disciplinesSubtitle(disciplines.length),
          ),
        ),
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
                onEdit: () => _edit(context, ref, d, registered),
                onDelete: registered > 0 ? null : () => _delete(context, ref, d),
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
    required this.onEdit,
    required this.onDelete,
    required this.onMove,
  });

  final Discipline discipline;

  /// Participants registered; > 0 locks distance, stroke and deleting.
  final int registered;
  final int index;
  final int count;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;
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
                child: Icon(registered > 0 ? Icons.lock_outline : Icons.person_outline,
                    size: 16, color: scheme.onSurfaceVariant)),
            const SizedBox(width: Space.xs),
            Text(l.disciplineRegistered(registered),
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant, fontFeatures: tabularFigures)),
          ],
        ),
        onTap: onEdit,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: l.editItem(name),
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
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
                  onPressed: index > 0 ? () => onMove(index - 1) : null,
                  child: Text(l.moveUp),
                ),
                MenuItemButton(
                  leadingIcon: const Icon(Icons.arrow_downward),
                  onPressed: index < count - 1 ? () => onMove(index + 1) : null,
                  child: Text(l.moveDown),
                ),
                const Divider(),
                MenuItemButton(
                  leadingIcon: Icon(Icons.delete_outline, color: scheme.error),
                  onPressed: onDelete,
                  child: Text(onDelete == null ? l.disciplineDeleteLocked : l.deleteEllipsis),
                ),
              ],
            ),
            ReorderableDragStartListener(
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
