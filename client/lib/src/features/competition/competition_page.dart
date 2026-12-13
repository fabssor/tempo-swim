import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/connection_status_chip.dart';
import '../../widgets/messages.dart';
import '../competitions/competition_dialog.dart';
import '../participants/participants_tab.dart';
import '../heats/heats_tab.dart';
import '../participants/registration_tab.dart';
import 'age_groups_tab.dart';
import 'competition_provider.dart';
import 'disciplines_tab.dart';
import '../../l10n/l10n.dart';

/// One competition: disciplines, participants, registration, age groups and
/// heats, in the order they are usually set up.
class CompetitionPage extends ConsumerWidget {
  const CompetitionPage({super.key, required this.competitionId});

  final Int64 competitionId;

  static Route<void> route(Int64 competitionId) =>
      MaterialPageRoute(builder: (_) => CompetitionPage(competitionId: competitionId));

  Future<void> _edit(BuildContext context, WidgetRef ref, CompetitionSetup setup) async {
    final c = setup.competition;
    final input = await showDialog<CompetitionInput>(
      context: context,
      builder: (_) => CompetitionDialog(
          initial: CompetitionInput(name: c.name, date: c.date, location: c.location)),
    );
    if (input == null) return;
    try {
      await ref
          .read(competitionProvider(competitionId).notifier)
          .updateDetails(name: input.name, date: input.date, location: input.location);
    } catch (e) {
      if (context.mounted) showError(context, context.l10n.errorSaveCompetition, e);
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, CompetitionSetup setup) async {
    final l = context.l10n;
    final ok = await confirm(context,
        title: l.competitionDeleteTitle,
        message: l.competitionDeleteMessage(setup.competition.name),
        action: l.competitionDeleteAction);
    if (!ok) return;
    try {
      await ref.read(competitionProvider(competitionId).notifier).delete();
      if (context.mounted) Navigator.of(context).pop();
    } catch (e) {
      if (context.mounted) showError(context, l.errorDeleteCompetition, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(competitionProvider(competitionId));
    final data = setup.value;
    final editable = data != null && !data.deleted;
    final l = context.l10n;

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(data?.competition.name ?? l.competitionFallbackTitle, overflow: TextOverflow.ellipsis),
          actions: [
            const ConnectionStatusChip(),
            const SizedBox(width: Space.s),
            if (editable) ...[
              IconButton(
                tooltip: l.competitionEditTooltip,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _edit(context, ref, data),
              ),
              // Destructive and rare: kept in a menu, away from everyday actions.
              MenuAnchor(
                builder: (context, controller, _) => IconButton(
                  tooltip: l.moreActions,
                  icon: const Icon(Icons.more_vert),
                  onPressed: () => controller.isOpen ? controller.close() : controller.open(),
                ),
                menuChildren: [
                  MenuItemButton(
                    leadingIcon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                    onPressed: () => _delete(context, ref, data),
                    child: Text(l.competitionDeleteMenu),
                  ),
                ],
              ),
            ],
            const SizedBox(width: Space.s),
          ],
          bottom: editable
              ? TabBar(tabs: [
                  Tab(icon: const Icon(Icons.format_list_numbered), text: l.tabDisciplines),
                  Tab(icon: const Icon(Icons.person_outline), text: l.tabParticipants),
                  Tab(icon: const Icon(Icons.how_to_reg_outlined), text: l.tabRegistration),
                  Tab(icon: const Icon(Icons.groups_outlined), text: l.tabAgeGroups),
                  Tab(icon: const Icon(Icons.pool_outlined), text: l.tabHeats),
                ])
              : null,
        ),
        body: AsyncValueView(
          value: setup,
          onRetry: () => ref.invalidate(competitionProvider(competitionId)),
          builder: (data) {
            if (data.deleted) {
              return EmptyState(
                icon: Icons.delete_sweep_outlined,
                title: l.competitionDeletedTitle,
                message: l.competitionDeletedMessage,
                action: FilledButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  label: Text(l.competitionsBack),
                ),
              );
            }
            return TabBarView(children: [
              DisciplinesTab(competitionId: competitionId, setup: data),
              ParticipantsTab(competitionId: competitionId, setup: data),
              RegistrationTab(competitionId: competitionId, setup: data),
              AgeGroupsTab(competitionId: competitionId, competition: data.competition),
              HeatsTab(competitionId: competitionId, setup: data),
            ]);
          },
        ),
      ),
    );
  }
}
