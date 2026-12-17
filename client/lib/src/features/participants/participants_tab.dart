import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/heats.dart';
import '../../domain/participants.dart';
import '../../generated/tempo/v1/participant.pb.dart';
import '../../theme/app_theme.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/layout.dart';
import '../../widgets/messages.dart';
import '../competition/competition_provider.dart';
import '../heats/heats_provider.dart';
import '../results/results_provider.dart';
import 'clubs_dialog.dart';
import 'import_dialog.dart';
import 'participant_dialog.dart';
import 'participants_provider.dart';
import '../../l10n/l10n.dart';

/// Participants of a competition: search, add, edit, delete, import.
class ParticipantsTab extends ConsumerStatefulWidget {
  const ParticipantsTab({super.key, required this.competitionId, required this.setup});

  final Int64 competitionId;
  final CompetitionSetup setup;

  @override
  ConsumerState<ParticipantsTab> createState() => _ParticipantsTabState();
}

class _ParticipantsTabState extends ConsumerState<ParticipantsTab> {
  final _search = TextEditingController();

  RosterNotifier get _notifier => ref.read(rosterProvider(widget.competitionId).notifier);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// The id of the club named [name], creating the club if needed; null for
  /// an empty name.
  Future<Int64?> _clubId(Roster roster, String name) async {
    if (name.isEmpty) return null;
    final existing = roster.clubs.where((c) => c.name.toLowerCase() == name.toLowerCase()).firstOrNull;
    return existing?.id ?? (await _notifier.addClub(name)).id;
  }

  Future<void> _openDialog(Roster roster, {Participant? initial}) async {
    await showDialog<void>(
      context: context,
      builder: (_) => Consumer(
        builder: (context, ref, _) {
          // Live: clubs created and swimmers added meanwhile count for
          // suggestions and duplicate checks.
          final current = ref.watch(rosterProvider(widget.competitionId)).value ?? roster;
          return ParticipantDialog(
            initial: initial,
            competition: widget.setup.competition,
            disciplines: widget.setup.disciplines,
            clubs: current.clubs,
            participants: current.participants,
            onSave: (input) => _save(context, current, input, initial),
          );
        },
      ),
    );
  }

  /// How many swimmers lose their lane if [changed] (null: deleted) replaces
  /// [participant].
  int _lanesLostBy(Participant participant, Participant? changed) => lanesLost(
        competition: widget.setup.competition,
        disciplines: widget.setup.disciplines,
        participants: [
          for (final x in ref.read(rosterProvider(widget.competitionId)).value?.participants ?? const <Participant>[])
            if (x.id != participant.id) x else ?changed,
        ],
        heatsOf: ref.read(heatsProvider(widget.competitionId)).value?.of ?? (_) => const [],
      );

  /// Names of the swimmers with a time that replacing [participant] by
  /// [changed] (null: deleted) would put at stake; the server refuses that.
  String? _timesAtStake(Participant participant, Participant? changed) {
    final results = ref.read(resultsProvider(widget.competitionId)).value;
    if (results == null) return null;
    final stake = timesAtStake(
      before: widget.setup.competition,
      participants: [participant],
      changes: {participant.id: changed},
      disciplines: widget.setup.disciplines,
      heatsOf: ref.read(heatsProvider(widget.competitionId)).value?.of ?? (_) => const [],
      hasTime: results.has,
    );
    return stake.isEmpty ? null : stake.map(fullName).join(', ');
  }

  Future<bool> _save(BuildContext dialogContext, Roster roster, ParticipantInput input, Participant? initial) async {
    if (initial != null) {
      final changed = initial.deepCopy()
        ..birthYear = input.birthYear
        ..gender = input.gender
        ..disciplineIds.clear()
        ..disciplineIds.addAll(input.disciplineIds);
      if (_timesAtStake(initial, changed) case final names?) {
        showError(dialogContext, dialogContext.l10n.errorSaveParticipant, dialogContext.l10n.timesKeptMessage(names));
        return false;
      }
      // Another category or fewer disciplines can take the swimmer out of their heats.
      final lost = _lanesLostBy(initial, changed);
      if (lost > 0 &&
          !await confirm(dialogContext,
              title: dialogContext.l10n.lanesLostTitle,
              message: dialogContext.l10n.lanesLostMessage(lost),
              action: dialogContext.l10n.actionSave,
              icon: Icons.edit_outlined)) {
        return false;
      }
    }
    try {
      final clubId = await _clubId(roster, input.clubName);
      if (initial == null) {
        await _notifier.addParticipant(
          firstName: input.firstName,
          lastName: input.lastName,
          birthYear: input.birthYear,
          gender: input.gender,
          clubId: clubId,
          disciplineIds: input.disciplineIds,
        );
      } else {
        await _notifier.updateParticipant(
          initial.id,
          firstName: input.firstName,
          lastName: input.lastName,
          birthYear: input.birthYear,
          gender: input.gender,
          clubId: clubId,
        );
        final before = initial.disciplineIds.toSet();
        if (before.length != input.disciplineIds.length || !before.containsAll(input.disciplineIds)) {
          await _notifier.setRegistrations(initial.id, input.disciplineIds);
        }
      }
      return true;
    } catch (e) {
      if (dialogContext.mounted) showError(dialogContext, dialogContext.l10n.errorSaveParticipant, e);
      return false;
    }
  }

  Future<void> _delete(Participant p) async {
    final l = context.l10n;
    // A swimmer with a time stays, also in setup.
    if (_timesAtStake(p, null) != null) {
      showError(context, l.errorDeleteParticipant, l.participantDeleteLocked(fullName(p)));
      return;
    }
    final lost = _lanesLostBy(p, null);
    final ok = await confirm(
      context,
      title: l.participantDeleteTitle,
      message: [
        l.participantDeleteMessage(fullName(p), p.disciplineIds.length),
        if (lost > 0) l.lanesLostMessage(lost),
      ].join(' '),
      action: l.participantDeleteAction,
    );
    if (!ok) return;
    try {
      await _notifier.deleteParticipant(p.id);
    } catch (e) {
      if (mounted) showError(context, l.errorDeleteParticipant, e);
    }
  }

  Future<void> _import() async {
    final result = await showDialog<({int added, int skipped})>(
      context: context,
      builder: (_) => ImportDialog(competitionId: widget.competitionId),
    );
    if (result == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.importResult(result.added, result.skipped))),
    );
  }

  void _clubs() => showDialog<void>(
    context: context,
    builder: (_) => ClubsDialog(competitionId: widget.competitionId),
  );

  @override
  Widget build(BuildContext context) {
    final roster = ref.watch(rosterProvider(widget.competitionId));
    // Loaded for the checks before a change, without rebuilding the list.
    ref.listen(heatsProvider(widget.competitionId), (_, _) {});
    ref.listen(resultsProvider(widget.competitionId), (_, _) {});
    return AsyncValueView(
      value: roster,
      onRetry: () => ref.invalidate(rosterProvider(widget.competitionId)),
      builder: _content,
    );
  }

  Widget _content(Roster roster) {
    final l = context.l10n;
    // Once the competition runs, the whole setup is fixed.
    final locked = widget.setup.competition.started;
    if (roster.participants.isEmpty) {
      if (locked) {
        return EmptyState(icon: Icons.person_add_alt, title: l.setupLockedTitle, message: l.setupLockedDetail);
      }
      return EmptyState(
        icon: Icons.person_add_alt,
        title: l.participantsEmptyTitle,
        message: l.participantsEmptyMessage,
        action: Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          alignment: WrapAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: () => _openDialog(roster),
              icon: const Icon(Icons.person_add_alt),
              label: Text(l.participantAdd),
            ),
            OutlinedButton.icon(
              onPressed: _import,
              icon: const Icon(Icons.download_outlined),
              label: Text(l.importEllipsis),
            ),
          ],
        ),
      );
    }

    final query = _search.text.trim().toLowerCase();
    final shown = query.isEmpty
        ? roster.participants
        : roster.participants
            .where((p) => searchText(p, [p.birthYear, roster.club(p.clubId)?.name]).contains(query))
            .toList();
    final n = roster.participants.length;
    final clubs = roster.clubs.length;

    return SectionPage(
      title: l.tabParticipants,
      subtitle: l.participantsSubtitle(n, clubs),
      actions: [
        OutlinedButton.icon(
          onPressed: locked ? null : _clubs,
          icon: const Icon(Icons.shield_outlined),
          label: Text(l.clubsTitle),
        ),
        OutlinedButton.icon(
          onPressed: locked ? null : _import,
          icon: const Icon(Icons.download_outlined),
          label: Text(l.importEllipsis),
        ),
        FilledButton.icon(
          onPressed: locked ? null : () => _openDialog(roster),
          icon: const Icon(Icons.person_add_alt),
          label: Text(l.participantAdd),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (locked)
            Padding(
              padding: pagePadding(context, top: Space.s, bottom: 0),
              child: ContentWidth(
                child: InlineMessage(l.setupLockedTitle, kind: MessageKind.info, detail: l.setupLockedDetail),
              ),
            ),
          Padding(
            padding: pagePadding(context, top: Space.s, bottom: Space.m),
            child: ContentWidth(
              child: TextField(
                controller: _search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: l.participantsSearchHint,
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l.clearSearch,
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(_search.clear),
                        ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.all(Space.l),
              child: Text(l.searchNoMatch(_search.text.trim()), textAlign: TextAlign.center),
            ),
          Expanded(
            child: ListView.builder(
              padding: pagePadding(context, top: 0),
              itemCount: shown.length,
              itemBuilder: (context, index) {
                final p = shown[index];
                return ContentWidth(
                  key: ValueKey(p.id),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: Space.s),
                    child: _ParticipantCard(
                      participant: p,
                      clubName: roster.club(p.clubId)?.name,
                      category: categoryOf(widget.setup.competition, p),
                      onEdit: locked ? null : () => _openDialog(roster, initial: p),
                      onDelete: locked ? null : () => _delete(p),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticipantCard extends StatelessWidget {
  const _ParticipantCard({
    required this.participant,
    required this.clubName,
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  final Participant participant;
  final String? clubName;
  final Category? category;
  /// Null while the setup is locked.
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);
    final p = participant;
    final name = fullName(p);
    final registered = p.disciplineIds.length;
    final l = context.l10n;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        shape: const RoundedRectangleBorder(),
        contentPadding: const EdgeInsets.only(left: Space.m, right: Space.s),
        title: Text(participantName(p), style: theme.textTheme.titleMedium),
        subtitle: Wrap(
          spacing: Space.m,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('${p.birthYear}', style: muted?.copyWith(fontFeatures: tabularFigures)),
            if (category != null)
              Text(category!.label(l), style: muted)
            else
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.warning_amber_rounded, size: 16, color: context.statusColors.onWarningContainer),
                  const SizedBox(width: Space.xs),
                  Text(l.noAgeGroup(genderLabel(l, p.gender)), style: muted),
                ],
              ),
            if (clubName != null)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(child: Icon(Icons.shield_outlined, size: 16, color: scheme.onSurfaceVariant)),
                  const SizedBox(width: Space.xs),
                  Text(clubName!, style: muted),
                ],
              ),
            Text(
              registered == 0 ? l.notRegistered : l.disciplineCount(registered),
              style: muted,
            ),
          ],
        ),
        onTap: onEdit,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(tooltip: l.editItem(name), icon: const Icon(Icons.edit_outlined), onPressed: onEdit),
            IconButton(tooltip: l.deleteItem(name), icon: const Icon(Icons.delete_outline), onPressed: onDelete),
          ],
        ),
      ),
    );
  }
}
