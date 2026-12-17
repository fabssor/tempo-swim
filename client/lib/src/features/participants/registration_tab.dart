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
import '../competition/start_flow.dart';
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
  static const _nameWidth = 280.0;
  static const _allWidth = 72.0;
  static const _minCellWidth = 120.0;
  static const _rowHeight = 52.0;

  final _search = TextEditingController();

  // The name column and the cells scroll together, but only the cells
  // scroll sideways: the names stay in view.
  final _namesScroll = ScrollController();
  final _cellsScroll = ScrollController();
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    void follow(ScrollController from, ScrollController to) => from.addListener(() {
          if (_syncing || !to.hasClients || to.offset == from.offset) return;
          _syncing = true;
          to.jumpTo(from.offset);
          _syncing = false;
        });
    follow(_namesScroll, _cellsScroll);
    follow(_cellsScroll, _namesScroll);
  }

  /// Participants with a request in flight; their checkboxes are disabled.
  final _pending = <Int64>{};

  /// Unregistering a swimmer takes them out of the heat.
  CompetitionHeats? _heats;

  /// Swimmers with a result cannot be unregistered from that discipline.
  CompetitionResults? _results;

  RosterNotifier get _notifier => ref.read(rosterProvider(widget.competitionId).notifier);

  @override
  void dispose() {
    _search.dispose();
    _namesScroll.dispose();
    _cellsScroll.dispose();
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

  /// Once the competition runs, nothing can be changed.
  bool get _locked => widget.setup.competition.started;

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
    final registrations = roster.participants.fold(0, (n, p) => n + p.disciplineIds.length);
    final theme = Theme.of(context);
    final rule = BorderSide(color: theme.colorScheme.outlineVariant);

    return SectionPage(
      title: l.tabRegistration,
      subtitle: l.registrationSubtitle(registrations),
      notice: _locked ? SetupLockLine(competitionId: widget.competitionId) : null,
      child: Padding(
        padding: pagePadding(context, top: Space.s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(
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
            ),
            const SizedBox(height: Space.m),
            Expanded(
              child: Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: shown.isEmpty
                    ? Center(child: Text(l.searchNoMatch(_search.text.trim())))
                    : LayoutBuilder(builder: (context, box) {
                        // The disciplines share the free width, at least 120 px each.
                        final free = box.maxWidth - _nameWidth - _all;
                        final cell = (free / disciplines.length).clamp(_minCellWidth, double.infinity);
                        final cellsWidth = _all + cell * disciplines.length;
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              width: _nameWidth,
                              decoration: BoxDecoration(border: Border(right: rule)),
                              child: Column(
                                children: [
                                  _headerCell(Align(
                                    alignment: AlignmentDirectional.bottomStart,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: Space.m),
                                      child: Text(l.registrationParticipant, style: _labelStyle),
                                    ),
                                  )),
                                  Expanded(
                                    child: ListView.builder(
                                      controller: _namesScroll,
                                      itemExtent: _rowHeight,
                                      itemCount: shown.length,
                                      itemBuilder: (context, i) => _line(_nameCell(shown[i], roster)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: SizedBox(
                                  width: cellsWidth,
                                  child: Column(
                                    children: [
                                      _headerCell(_header(disciplines, roster, cell)),
                                      Expanded(
                                        child: ListView.builder(
                                          controller: _cellsScroll,
                                          itemExtent: _rowHeight,
                                          itemCount: shown.length,
                                          itemBuilder: (context, i) => _line(_cells(shown[i], disciplines, cell)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The "All" column; not drawn while locked.
  double get _all => _locked ? 0 : _allWidth;

  TextStyle get _labelStyle {
    final theme = Theme.of(context);
    return theme.textTheme.labelMedium!.copyWith(color: theme.colorScheme.onSurfaceVariant);
  }

  /// The header line: as tall as two lines of discipline names.
  Widget _headerCell(Widget child) => Container(
        height: 56,
        padding: const EdgeInsets.only(bottom: Space.s),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant))),
        child: child,
      );

  Widget _line(Widget child) => DecoratedBox(
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant))),
        child: child,
      );

  Widget _header(List<Discipline> disciplines, Roster roster, double cell) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!_locked) SizedBox(width: _all, child: Text(l.registrationAll, textAlign: TextAlign.center, style: _labelStyle)),
        for (final d in disciplines)
          SizedBox(
            width: cell,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(disciplineName(l, d),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge),
                Text('${registrationCount(roster.participants, d.id)}',
                    style: _labelStyle.copyWith(fontFeatures: tabularFigures)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _nameCell(Participant p, Roster roster) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final category = categoryOf(widget.setup.competition, p);
    final club = roster.club(p.clubId)?.name;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.m),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(participantName(p),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
          Row(
            children: [
              Text(category?.label(l) ?? l.noAgeGroup(genderLabel(l, p.gender)), style: muted),
              if (club != null) ...[
                const SizedBox(width: Space.m),
                Flexible(child: Text(club, maxLines: 1, overflow: TextOverflow.ellipsis, style: muted)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _cells(Participant p, List<Discipline> disciplines, double cell) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = context.l10n;
    final name = fullName(p);
    final busy = _pending.contains(p.id);
    final registered = p.disciplineIds.toSet();
    final count = disciplines.where((d) => registered.contains(d.id)).length;
    // Locked: a read-only list of check marks, not a form that cannot be used.
    Widget mark(bool on, String label) => Semantics(
          label: label,
          checked: on,
          child: on ? Icon(Icons.check, size: 20, color: scheme.onSurface) : const SizedBox(),
        );
    return Row(
      children: [
        if (!_locked)
          SizedBox(
            width: _all,
            child: Center(
              child: Checkbox(
                tristate: true,
                // Neutral: "all" is a shortcut, not a registration of its own.
                fillColor: WidgetStateProperty.resolveWith(
                    (states) => states.contains(WidgetState.selected) ? scheme.onSurfaceVariant : null),
                value: count == 0 ? false : (count == disciplines.length ? true : null),
                semanticLabel: l.registrationAllFor(name),
                onChanged: busy
                    ? null
                    : (_) => _set(p, [
                          for (final d in disciplines)
                            if (count != disciplines.length || _hasResult(p, d)) d.id,
                        ]),
              ),
            ),
          ),
        for (final d in disciplines)
          SizedBox(
            width: cell,
            child: Center(
              child: _locked
                  ? mark(registered.contains(d.id), '$name: ${disciplineName(l, d)}')
                  : _hasResult(p, d)
                      // Kept by a time: a check with a small lock, the reason as tooltip.
                      ? Tooltip(
                          message: l.registrationHasResult(name, disciplineName(l, d)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              mark(true, '$name: ${disciplineName(l, d)}'),
                              Icon(Icons.lock_outline, size: 14, color: scheme.onSurfaceVariant),
                            ],
                          ),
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
          ),
      ],
    );
  }
}
