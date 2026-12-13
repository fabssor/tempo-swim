import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/age_groups.dart';
import '../../domain/participants.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../theme/app_theme.dart';
import '../../widgets/layout.dart';
import '../../widgets/messages.dart';
import '../heats/heats_provider.dart';
import '../participants/participants_provider.dart';
import 'age_group_editor.dart';
import 'competition_provider.dart';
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
    // Heats are formed per category: the age groups are fixed while any exist.
    final locked = ref.watch(heatsProvider(widget.competitionId)).value?.any ?? false;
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
    final noDate = widget.competition.date.isEmpty;
    final editButton = FilledButton.icon(
      onPressed: locked ? null : () => setState(() => _editing = true),
      icon: Icon(groups.isEmpty ? Icons.auto_awesome : Icons.edit_outlined),
      label: Text(groups.isEmpty ? l.ageGroupsSetUp : l.ageGroupsEdit),
    );

    return ListView(
      padding: pagePadding(context),
      children: [
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                l.ageGroupsTitle,
                subtitle: l.ageGroupsSubtitle,
                trailing: groups.isEmpty ? null : editButton,
              ),
              const SizedBox(height: Space.s),
              InlineMessage(
                l.ageFormula(year),
                kind: noDate ? MessageKind.warning : MessageKind.info,
                detail: noDate
                    ? l.ageFormulaNoDate
                    : l.ageFormulaDate,
              ),
              if (locked) ...[
                const SizedBox(height: Space.s),
                InlineMessage(l.ageGroupsLocked, kind: MessageKind.info, detail: l.ageGroupsLockedDetail),
              ],
              const SizedBox(height: Space.m),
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
                  clipBehavior: Clip.antiAlias,
                  child: Column(children: [
                    for (var i = 0; i < groups.length; i++) ...[
                      if (i > 0) const Divider(),
                      ListTile(
                        shape: const RoundedRectangleBorder(),
                        leading: ExcludeSemantics(child: Icon(Icons.groups_outlined, color: scheme.primary)),
                        title: Text(ageGroupLabel(l, groups[i]),
                            style: theme.textTheme.titleMedium?.copyWith(fontFeatures: tabularFigures)),
                        subtitle: Text(birthYearsLabel(l, groups[i], year),
                            style: TextStyle(fontFeatures: tabularFigures, color: scheme.onSurfaceVariant)),
                        trailing: counts == null
                            ? null
                            : AgeGroupCountLabel(female: counts.female[i], male: counts.male[i]),
                      ),
                    ],
                  ]),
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
    );
  }
}
