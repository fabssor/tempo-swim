import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/dates.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/async_value_view.dart';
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
class CompetitionPage extends ConsumerStatefulWidget {
  const CompetitionPage({super.key, required this.competitionId});

  final Int64 competitionId;

  // Fades instead of sliding: the sidebar stays where it is.
  static Route<void> route(Int64 competitionId) => PageRouteBuilder(
        pageBuilder: (_, _, _) => CompetitionPage(competitionId: competitionId),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
        transitionDuration: const Duration(milliseconds: 200),
        reverseTransitionDuration: const Duration(milliseconds: 150),
      );

  @override
  ConsumerState<CompetitionPage> createState() => _CompetitionPageState();
}

class _CompetitionPageState extends ConsumerState<CompetitionPage> {
  int _section = 0;

  Int64 get competitionId => widget.competitionId;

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
  Widget build(BuildContext context) {
    final setup = ref.watch(competitionProvider(competitionId));
    final data = setup.value;
    final editable = data != null && !data.deleted;
    final l = context.l10n;
    final sections = [
      (Icons.format_list_numbered, l.tabDisciplines),
      (Icons.person_outline, l.tabParticipants),
      (Icons.how_to_reg_outlined, l.tabRegistration),
      (Icons.groups_outlined, l.tabAgeGroups),
      (Icons.pool_outlined, l.tabHeats),
    ];
    final competition = data?.competition;

    return AppShell(
      title: competition?.name ?? l.competitionFallbackTitle,
      subtitle: !editable
          ? null
          : [
              competition!.date.isEmpty ? l.competitionNoDate : formatIsoDate(l, competition.date),
              if (competition.location.isNotEmpty) competition.location,
            ].join(' · '),
      back: SidebarEntry(
        icon: Icons.arrow_back,
        label: l.competitionsAll,
        onTap: () => Navigator.of(context).pop(),
      ),
      entries: [
        if (editable)
          for (final (i, (icon, label)) in sections.indexed)
            SidebarEntry(
              icon: icon,
              label: label,
              selected: i == _section,
              onTap: () => setState(() => _section = i),
            ),
      ],
      actions: [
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
      ],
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
          // Keeps search texts, selections and scroll positions when
          // switching between sections.
          return IndexedStack(
            index: _section,
            sizing: StackFit.expand,
            children: [
              DisciplinesTab(competitionId: competitionId, setup: data),
              ParticipantsTab(competitionId: competitionId, setup: data),
              RegistrationTab(competitionId: competitionId, setup: data),
              AgeGroupsTab(competitionId: competitionId, competition: data.competition),
              HeatsTab(competitionId: competitionId, setup: data),
            ],
          );
        },
      ),
    );
  }
}
