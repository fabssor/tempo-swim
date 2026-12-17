import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/age_groups.dart';
import '../../domain/heats.dart';
import '../../domain/participants.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../generated/tempo/v1/heat.pb.dart';
import '../../theme/app_theme.dart';
import '../../widgets/layout.dart';
import '../../widgets/messages.dart';
import '../../widgets/plain_table.dart';
import '../heats/heats_provider.dart';
import '../participants/participants_provider.dart';
import '../results/results_provider.dart';
import 'age_group_editor.dart';
import 'competition_provider.dart';
import 'start_flow.dart';
import '../../l10n/l10n.dart';

/// Shows the age groups of a competition and switches to the editor.
class AgeGroupsTab extends ConsumerStatefulWidget {
  const AgeGroupsTab({super.key, required this.competitionId, required this.competition});

  final Int64 competitionId;
  final Competition competition;

  @override
  ConsumerState<AgeGroupsTab> createState() => _AgeGroupsTabState();
}

class _AgeGroupsTabState extends ConsumerState<AgeGroupsTab> {
  bool _editing = false;

  Future<void> _save(List<AgeGroup> groups) async {
    final l = context.l10n;
    final changed = widget.competition.deepCopy()
      ..ageGroups.clear()
      ..ageGroups.addAll(groups);
    final disciplines = ref.read(competitionProvider(widget.competitionId)).value?.disciplines ?? const [];
    final participants = ref.read(rosterProvider(widget.competitionId)).value?.participants ?? const [];
    final heatsOf = ref.read(heatsProvider(widget.competitionId)).value?.of ?? (_) => const <Heat>[];
    // Swimmers with a time keep their category.
    final results = ref.read(resultsProvider(widget.competitionId)).value;
    if (results != null) {
      final stake = timesAtStake(
        before: widget.competition,
        after: changed,
        participants: participants,
        disciplines: disciplines,
        heatsOf: heatsOf,
        hasTime: results.has,
      );
      if (stake.isNotEmpty) {
        showError(context, l.errorSaveAgeGroups, l.timesKeptMessage(stake.map(fullName).join(', ')));
        return;
      }
    }
    // New age groups can take swimmers out of their heats: say so first.
    final lost = lanesLost(
      competition: changed,
      disciplines: disciplines,
      participants: participants,
      heatsOf: heatsOf,
    );
    if (lost > 0 &&
        !await confirm(context,
            title: l.lanesLostTitle, message: l.lanesLostMessage(lost), action: l.actionSave, icon: Icons.edit_outlined)) {
      return;
    }
    try {
      await ref.read(competitionProvider(widget.competitionId).notifier).setAgeGroups(groups);
      if (mounted) setState(() => _editing = false);
    } catch (e) {
      if (mounted) showError(context, context.l10n.errorSaveAgeGroups, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final year = referenceYear(widget.competition);
    final participants = ref.watch(rosterProvider(widget.competitionId)).value?.participants ?? const [];
    // Loaded for the checks before a change, without rebuilding the page.
    ref.listen(heatsProvider(widget.competitionId), (_, _) {});
    ref.listen(resultsProvider(widget.competitionId), (_, _) {});
    // Fixed once the competition runs.
    final locked = widget.competition.started;
    if (_editing && !locked) {
      return AgeGroupEditor(
        initial: widget.competition.ageGroups,
        referenceYear: year,
        participants: participants,
        onSave: _save,
        onCancel: () => setState(() => _editing = false),
      );
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final groups = widget.competition.ageGroups;
    final l = context.l10n;
    final gaps = ageGroupGaps(l, groups);
    final counts = participants.isEmpty ? null : countByAgeGroup(groups, participants, year);
    final detail = theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, fontFeatures: tabularFigures);
    final editButton = FilledButton.icon(
      onPressed: locked ? null : () => setState(() => _editing = true),
      icon: Icon(groups.isEmpty ? Icons.auto_awesome : Icons.edit_outlined),
      label: Text(groups.isEmpty ? l.ageGroupsSetUp : l.ageGroupsEdit),
    );

    return SectionPage(
      title: l.ageGroupsTitle,
      subtitle: l.ageGroupsSubtitle,
      actions: [if (groups.isNotEmpty) editButton],
      notice: locked ? SetupLockLine(competitionId: widget.competitionId) : null,
      child: ListView(
        padding: pagePadding(context, top: Space.s),
        children: [
          ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (groups.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(Space.l),
                      child: Column(
                        children: [
                          Text(l.ageGroupsNone, style: theme.textTheme.titleMedium),
                          const SizedBox(height: Space.xs),
                          Text(l.ageGroupsNoneMessage,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                          if (counts != null) AgeGroupCountLabel(female: counts.female[0], male: counts.male[0]),
                          const SizedBox(height: Space.m),
                          editButton,
                        ],
                      ),
                    ),
                  )
                else
                  Card(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    // Group, Born, Female, Male (ui-review 6.6).
                    child: PlainTable(
                      columns: [
                        PlainColumn(l.columnAgeGroup, flex: 2, minWidth: 120),
                        PlainColumn(l.columnBorn, flex: 3, minWidth: 180),
                        PlainColumn(l.columnFemale, width: 88, end: true),
                        PlainColumn(l.columnMale, width: 88, end: true),
                      ],
                      rows: [
                        for (var i = 0; i < groups.length; i++)
                          PlainRow([
                            Text(ageGroupLabel(l, groups[i]),
                                style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500, fontFeatures: tabularFigures)),
                            Text(birthYearsLabel(l, groups[i], year), style: detail),
                            Text(counts == null ? '' : '${counts.female[i]}', style: detail),
                            Text(counts == null ? '' : '${counts.male[i]}', style: detail),
                          ]),
                      ],
                    ),
                  ),
                if (counts != null && counts.unassigned > 0) ...[
                  const SizedBox(height: Space.m),
                  InlineMessage(
                    l.ageGroupsUnassigned(counts.unassigned),
                    kind: MessageKind.warning,
                    detail: '${l.ageGroupsUnassignedDetail} ${l.ageGroupsUnassignedHint}',
                  ),
                ] else if (gaps.isNotEmpty) ...[
                  const SizedBox(height: Space.m),
                  InlineMessage(
                    l.ageGroupsGaps(gaps.join(', ')),
                    kind: MessageKind.warning,
                    detail: l.ageGroupsGapsDetail,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
