import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/disciplines.dart';
import '../../domain/heats.dart';
import '../../domain/participants.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../generated/tempo/v1/participant.pb.dart';
import '../../theme/app_theme.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/layout.dart';
import '../../widgets/messages.dart';
import '../competition/competition_provider.dart';
import '../heats/heats_provider.dart';
import '../results/results_provider.dart';
import 'participants_provider.dart';
import '../../l10n/l10n.dart';

/// Grid of participants × disciplines; a checkbox per registration.
class RegistrationTab extends ConsumerStatefulWidget {
  const RegistrationTab({super.key, required this.competitionId, required this.setup});

  final Int64 competitionId;
  final CompetitionSetup setup;

  @override
  ConsumerState<RegistrationTab> createState() => _RegistrationTabState();
}

class _RegistrationTabState extends ConsumerState<RegistrationTab> {
  static const _nameWidth = 260.0;
  static const _allWidth = 64.0;
  static const _cellWidth = 120.0;

  final _search = TextEditingController();

  /// Participants with a request in flight; their checkboxes are disabled.
  final _pending = <Int64>{};

  /// Swimmers with a lane cannot be unregistered from that discipline.
  CompetitionHeats? _heats;

  /// Nor can swimmers with a result.
  CompetitionResults? _results;

  RosterNotifier get _notifier => ref.read(rosterProvider(widget.competitionId).notifier);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _set(Participant p, List<Int64> disciplineIds) async {
    final l = context.l10n;
    // While setting up, unregistering a swimmer takes them out of the heat.
    final lost = lanesLost(
      competition: widget.setup.competition,
      disciplines: widget.setup.disciplines,
      participants: [
        for (final x in ref.read(rosterProvider(widget.competitionId)).value?.participants ?? const <Participant>[])
          x.id == p.id ? (x.deepCopy()..disciplineIds.clear()..disciplineIds.addAll(disciplineIds)) : x,
      ],
      heatsOf: _heats?.of ?? (_) => const [],
    );
    if (lost > 0 &&
        !await confirm(context,
            title: l.lanesLostTitle,
            message: l.lanesLostMessage(lost),
            action: l.lanesLostAction,
            icon: Icons.how_to_reg_outlined)) {
      return;
    }
    if (!mounted) return;
    setState(() => _pending.add(p.id));
    try {
      await _notifier.setRegistrations(p.id, disciplineIds);
    } catch (e) {
      if (mounted) showError(context, context.l10n.errorChangeRegistration(fullName(p)), e);
    } finally {
      if (mounted) setState(() => _pending.remove(p.id));
    }
  }

  bool _hasResult(Participant p, Discipline d) => _results?.has(p.id, d.id) ?? false;

  /// The server refuses to unregister such a swimmer once the competition
  /// runs; while setting up, it takes them out of the heat.
  bool _isLocked(Participant p, Discipline d) =>
      ((_heats?.isAssigned(p.id, d.id) ?? false) && widget.setup.competition.started) || _hasResult(p, d);

  @override
  Widget build(BuildContext context) {
    final roster = ref.watch(rosterProvider(widget.competitionId));
    _heats = ref.watch(heatsProvider(widget.competitionId)).value;
    _results = ref.watch(resultsProvider(widget.competitionId)).value;
    return AsyncValueView(
      value: roster,
      onRetry: () => ref.invalidate(rosterProvider(widget.competitionId)),
      builder: _content,
    );
  }

  Widget _content(Roster roster) {
    final disciplines = widget.setup.disciplines;
    final l = context.l10n;
    if (disciplines.isEmpty || roster.participants.isEmpty) {
      return EmptyState(
        icon: Icons.how_to_reg_outlined,
        title: l.registrationEmptyTitle,
        message: disciplines.isEmpty ? l.registrationNeedDisciplines : l.registrationNeedParticipants,
      );
    }

    final query = _search.text.trim().toLowerCase();
    final shown = roster.participants
        .where((p) => query.isEmpty || searchText(p, [roster.club(p.clubId)?.name]).contains(query))
        .toList();
    final gridWidth = _nameWidth + _allWidth + disciplines.length * _cellWidth;
    final registrations = roster.participants.fold(0, (n, p) => n + p.disciplineIds.length);

    return Padding(
      padding: pagePadding(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            l.tabRegistration,
            subtitle: l.registrationSubtitle(registrations),
          ),
          const SizedBox(height: Space.s),
          Wrap(
            spacing: Space.m,
            runSpacing: Space.s,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 360,
                child: TextField(
                  controller: _search,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: l.registrationSearchHint,
                    isDense: true,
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
              Text(
                l.registrationLockInfo,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: Space.m),
          Expanded(
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: gridWidth > constraints.maxWidth ? gridWidth : constraints.maxWidth,
                    child: Column(
                      children: [
                        _header(disciplines, roster),
                        const Divider(height: 1),
                        Expanded(
                          child: shown.isEmpty
                              ? Center(child: Text(l.searchNoMatch(_search.text.trim())))
                              : ListView.separated(
                                  itemCount: shown.length,
                                  separatorBuilder: (_, _) => const Divider(height: 1),
                                  itemBuilder: (context, i) => _row(shown[i], disciplines, roster),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(List<Discipline> disciplines, Roster roster) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final l = context.l10n;
    return Container(
      color: theme.colorScheme.surfaceContainerHigh,
      padding: const EdgeInsets.symmetric(vertical: Space.s),
      child: Row(
        children: [
          SizedBox(
            width: _nameWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.m),
              child: Text(l.registrationParticipant, style: theme.textTheme.titleSmall),
            ),
          ),
          SizedBox(
            width: _allWidth,
            child: Text(l.registrationAll, textAlign: TextAlign.center, style: theme.textTheme.titleSmall),
          ),
          for (final d in disciplines)
            SizedBox(
              width: _cellWidth,
              child: Column(
                children: [
                  Text(disciplineName(l, d), textAlign: TextAlign.center, maxLines: 2, style: theme.textTheme.titleSmall),
                  Text(
                    l.disciplineRegistered(registrationCount(roster.participants, d.id)),
                    style: muted?.copyWith(fontFeatures: tabularFigures),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(Participant p, List<Discipline> disciplines, Roster roster) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final l = context.l10n;
    final name = fullName(p);
    final busy = _pending.contains(p.id);
    final registered = p.disciplineIds.toSet();
    final count = disciplines.where((d) => registered.contains(d.id)).length;
    final category = categoryOf(widget.setup.competition, p);
    final club = roster.club(p.clubId)?.name;

    return SizedBox(
      height: 56,
      child: Row(
        children: [
          SizedBox(
            width: _nameWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.m),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(participantName(p), overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyLarge),
                  Text(
                    [category?.label(l) ?? l.noAgeGroup(genderLabel(l, p.gender)), ?club].join(' · '),
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: _allWidth,
            child: Checkbox(
              tristate: true,
              value: count == 0 ? false : (count == disciplines.length ? true : null),
              semanticLabel: l.registrationAllFor(name),
              onChanged: busy
                  ? null
                  : (_) => _set(p, [
                        for (final d in disciplines)
                          if (count != disciplines.length || _isLocked(p, d)) d.id,
                      ]),
            ),
          ),
          for (final d in disciplines)
            SizedBox(
              width: _cellWidth,
              child: _isLocked(p, d)
                  ? Tooltip(
                      message: _hasResult(p, d)
                          ? l.registrationHasResult(name, disciplineName(l, d))
                          : l.registrationInHeat(name, disciplineName(l, d)),
                      child: Checkbox(value: true, semanticLabel: '$name: ${disciplineName(l, d)}', onChanged: null),
                    )
                  : Checkbox(
                      value: registered.contains(d.id),
                      semanticLabel: '$name: ${disciplineName(l, d)}',
                      onChanged: busy
                          ? null
                          : (v) => _set(p, [
                              for (final x in disciplines)
                                if (x.id == d.id ? v! : registered.contains(x.id)) x.id,
                            ]),
                    ),
            ),
        ],
      ),
    );
  }
}
