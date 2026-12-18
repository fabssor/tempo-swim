import 'package:fixnum/fixnum.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/disciplines.dart';
import '../../domain/heats.dart';
import '../../domain/participants.dart';
import '../../domain/results.dart';
import '../../domain/time_entry.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../generated/tempo/v1/participant.pb.dart';
import '../../generated/tempo/v1/result.pb.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/lane_tile.dart';
import '../../widgets/layout.dart';
import '../../widgets/messages.dart';
import '../competition/competition_provider.dart';
import '../competition/start_flow.dart';
import '../heats/heats_provider.dart';
import '../participants/participants_provider.dart';
import 'result_field.dart';
import 'results_provider.dart';

/// Time entry, one heat per page: a time or DNS, DNF, DSQ for every swimmer.
class TimesTab extends ConsumerStatefulWidget {
  const TimesTab({super.key, required this.competitionId, required this.setup});

  final Int64 competitionId;
  final CompetitionSetup setup;

  @override
  ConsumerState<TimesTab> createState() => _TimesTabState();
}

/// One input row: the lane (null: not in a heat) and its swimmer (null: free).
typedef _Row = ({int? lane, Participant? swimmer});

class _TimesTabState extends ConsumerState<TimesTab> {
  /// The page shown; null until the first one is built.
  TimeEntryKey? _current;

  /// The fields of the page shown, by discipline and swimmer.
  final _fields = <(Int64, Int64), GlobalKey<ResultFieldState>>{};

  /// The page's entry in the strip of heats.
  final _selectedChip = GlobalKey();

  /// All pages and the one shown, as of the last build.
  List<TimeEntryPage> _pages = const [];
  TimeEntryPage? _page;

  ResultsNotifier get _notifier => ref.read(resultsProvider(widget.competitionId).notifier);

  GlobalKey<ResultFieldState> _field(Int64 disciplineId, Int64 participantId) =>
      _fields.putIfAbsent((disciplineId, participantId), GlobalKey<ResultFieldState>.new);

  /// Saves what was typed, then shows the page [key] with the cursor in its
  /// first field. Stays if something typed cannot be saved.
  Future<void> _open(TimeEntryKey key) async {
    for (final field in _fields.values.toList()) {
      final state = field.currentState;
      if (state != null && !await state.commit()) {
        if (field.currentState != null) state.focus();
        return;
      }
    }
    if (!mounted) return;
    setState(() => _current = key);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final page = _page;
      if (page != null && page.swimmers.isNotEmpty) {
        _field(page.discipline.id, page.swimmers.first.id).currentState?.focus();
      }
      final chip = _selectedChip.currentContext;
      if (chip != null) Scrollable.ensureVisible(chip, alignment: 0.5);
    });
  }

  void _step(int step) {
    final page = _page;
    final target = page == null ? null : adjacentTimeEntryPage(_pages, page, step);
    if (target != null) _open(target.key);
  }

  /// Enter on [participantId]: the next swimmer, after the last one the next
  /// page.
  void _focusNext(Int64 participantId) {
    final page = _page;
    if (page == null) return;
    final next = page.swimmers.indexWhere((p) => p.id == participantId) + 1;
    if (next < page.swimmers.length) {
      _field(page.discipline.id, page.swimmers[next].id).currentState?.focus();
    } else if (adjacentTimeEntryPage(_pages, page, 1) case final following?) {
      _open(following.key);
    } else {
      _field(page.discipline.id, participantId).currentState?.unfocus();
    }
  }

  Future<bool> _save(Int64 disciplineId, Participant p, ResultEntry? entry, {String reason = ''}) async {
    // By name: the page may have moved on by the time saving fails.
    final errorAction = context.l10n.errorSaveResult(fullName(p));
    try {
      if (entry == null) {
        await _notifier.clear(disciplineId, p.id);
      } else {
        await _notifier.enter(disciplineId, p.id, entry, dsqReason: reason);
      }
      return true;
    } catch (e) {
      if (mounted) showError(context, errorAction, e);
      return false;
    }
  }

  /// Asks before a time far off the others is saved (null: no need to ask).
  Future<bool>? _confirm(Discipline d, Participant p, Roster roster, ResultEntry entry) {
    if (entry.status != ResultStatus.RESULT_STATUS_OK) return null;
    final results = ref.read(resultsProvider(widget.competitionId)).value;
    if (results == null) return null;
    final median = unlikelyAgainst(
      entry.timeMs,
      comparableTimes(widget.setup.competition, d.id, p, roster.registeredFor(d.id), results.all),
    );
    if (median == null) return null;
    return showDialog<bool>(
      context: context,
      builder: (context) {
        final l = context.l10n;
        return AlertDialog(
          title: Text(l.timesUnlikelyTitle(formatTime(entry.timeMs))),
          content: SizedBox(width: 420, child: Text(l.timesUnlikelyMessage(fullName(p), formatTime(median)))),
          actions: [
            // Focused: a second Enter must not save the typo.
            TextButton(
              autofocus: true,
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.timesUnlikelyCorrect),
            ),
            FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l.timesUnlikelySave)),
          ],
        );
      },
    ).then((save) => save ?? false);
  }

  Future<void> _disqualify(Discipline d, Participant p, Result? current) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _DsqDialog(name: fullName(p), reason: current?.dsqReason ?? ''),
    );
    if (reason == null || !mounted) return;
    await _save(d.id, p, (status: ResultStatus.RESULT_STATUS_DSQ, timeMs: 0), reason: reason);
  }


  Future<void> _setStarted({required bool started, bool resume = false}) =>
      setCompetitionStarted(context, ref, widget.competitionId, started: started, resume: resume);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (!widget.setup.competition.started) {
      final paused = widget.setup.competition.wasStarted;
      return SectionPage(
        title: l.tabTimes,
        child: EmptyState(
          icon: Icons.timer_outlined,
          title: paused ? l.timesPausedTitle : l.timesNotStartedTitle,
          message: paused ? l.timesPausedMessage : l.timesNotStartedMessage,
          action: FilledButton.icon(
            onPressed: widget.setup.disciplines.isEmpty ? null : () => _setStarted(started: true, resume: paused),
            icon: const Icon(Icons.play_arrow),
            label: Text(paused ? l.resumeAction : l.startAction),
          ),
        ),
      );
    }
    final heats = ref.watch(heatsProvider(widget.competitionId));
    final roster = ref.watch(rosterProvider(widget.competitionId));
    // Only whether the results are there: the rows, counts and chips watch
    // them themselves, so a new time does not rebuild the whole page.
    final resultsLoaded = ref.watch(resultsProvider(widget.competitionId)
        .select((r) => r.hasValue ? const AsyncData(true) : r.whenData((_) => true)));
    final loaded = (heats.value, roster.value, resultsLoaded.value);
    if (loaded case (final heats?, final roster?, true)) return _content(heats, roster);
    // Still loading, or failed.
    return SectionPage(
      title: context.l10n.tabTimes,
      child: AsyncValueView(
        value: heats,
        onRetry: () => ref.invalidate(heatsProvider(widget.competitionId)),
        builder: (_) => AsyncValueView(
          value: roster,
          onRetry: () => ref.invalidate(rosterProvider(widget.competitionId)),
          builder: (_) => AsyncValueView(
            value: resultsLoaded,
            onRetry: () => ref.invalidate(resultsProvider(widget.competitionId)),
            builder: (_) => const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }

  /// The page: its heat in the header, then the disciplines, its discipline's
  /// heats and the rows. Compact, so that 10 lanes fit on a laptop screen.
  Widget _content(CompetitionHeats heats, Roster roster) {
    final l = context.l10n;
    _pages = timeEntryPages(widget.setup.disciplines, heats.of, roster.registeredFor);
    final page = _page = findTimeEntryPage(_pages, _current);
    if (page == null || !roster.hasRegistrations) {
      // Started without swimmers: only the way back to setup helps.
      return SectionPage(
        title: l.tabTimes,
        child: EmptyState(
          icon: Icons.timer_outlined,
          title: l.resultsNone,
          message: l.timesNoSwimmers,
          action: FilledButton.icon(
            onPressed: () => _setStarted(started: false),
            icon: const Icon(Icons.undo),
            label: Text(l.reopenAction),
          ),
        ),
      );
    }
    // Stays on this page, whatever changes around it.
    _current = page.key;
    final discipline = page.discipline;
    _fields.removeWhere((key, _) => key.$1 != discipline.id || !page.swimmers.any((p) => p.id == key.$2));

    final heat = page.heat;
    final heatCount = _pages.where((p) => p.discipline.id == discipline.id && p.heat != null).length;
    Widget button(int step, String key, Widget Function(VoidCallback? onPressed) build) => Tooltip(
          message: key,
          child: build(adjacentTimeEntryPage(_pages, page, step) == null ? null : () => _step(step)),
        );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.pageUp): () => _step(-1),
        const SingleActivator(LogicalKeyboardKey.pageDown): () => _step(1),
      },
      child: SectionPage(
        title: disciplineName(l, discipline),
        titleDetail: heat != null
            ? l.timesHeatOf(heat.number, heatCount)
            : (heatCount == 0 ? l.timesRegistered : l.heatsUnassignedTitle),
        subtitle: heat == null ? null : heatCategory(widget.setup.competition, heat).label(l),
        actions: [
          // Always possible; the times are kept.
          TextButton(onPressed: () => _setStarted(started: false), child: Text(l.reopenAction)),
          button(
            -1,
            l.timesPreviousKey,
            (onPressed) => OutlinedButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.chevron_left),
              label: Text(l.timesPrevious),
            ),
          ),
          button(
            1,
            l.timesNextKey,
            (onPressed) => FilledButton.icon(
              onPressed: onPressed,
              icon: const Icon(Icons.chevron_right),
              iconAlignment: IconAlignment.end,
              label: Text(l.timesNext),
            ),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: pagePadding(context, top: Space.xs, bottom: Space.s),
              child: ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: _oneLine(_runningOrder(page))),
                        const SizedBox(width: Space.m),
                        _progress(discipline.id, page.swimmers),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              // Not a lazy list: Enter moves to fields further down.
              child: SingleChildScrollView(
                // A new page starts at the top.
                key: ValueKey(page.key),
                padding: pagePadding(context, top: 0, bottom: Space.s),
                child: ContentWidth(child: _card(page, roster)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Scrolls sideways instead of taking a second line.
  Widget _oneLine(Widget child) => ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
        child: SingleChildScrollView(scrollDirection: Axis.horizontal, child: child),
      );

  Widget _card(TimeEntryPage page, Roster roster) {
    final discipline = page.discipline;
    final heat = page.heat;
    if (heat == null && page.swimmers.isEmpty) return Text(context.l10n.heatsNotSeeded(0));
    final rows = <_Row>[
      if (heat == null)
        for (final p in page.swimmers) (lane: null, swimmer: p)
      else
        for (var lane = 1; lane <= discipline.laneCount; lane++)
          (
            lane: lane,
            swimmer: switch (swimmerInLane(heat, lane)) {
              null => null,
              final id => roster.participant(id),
            },
          ),
    ];
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, row) in rows.indexed) ...[
                if (i > 0) const Divider(height: 1),
                _row(discipline, row, roster),
              ],
            ],
          ),
        ),
        const SizedBox(height: Space.s),
        Text(context.l10n.timesHelp,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
  }

  /// Every page of the meet in running order, under short discipline labels:
  /// complete, this one (yellow) or open. A click opens the page.
  Widget _runningOrder(TimeEntryPage page) {
    final l = context.l10n;
    final pages = _pages;
    final groups = <Int64, List<(int, TimeEntryPage)>>{};
    for (final (i, p) in pages.indexed) {
      groups.putIfAbsent(p.discipline.id, () => []).add((i, p));
    }
    return Consumer(
      builder: (context, ref, _) {
        // A character per page, '1' if complete: rebuilt only when one changes.
        final complete = ref.watch(resultsProvider(widget.competitionId).select((r) => [
              for (final p in pages)
                p.swimmers.isNotEmpty && p.swimmers.every((s) => r.value?.has(s.id, p.discipline.id) ?? false)
                    ? '1'
                    : '0',
            ].join()));
        final theme = Theme.of(context);
        return Semantics(
          label: l.timesStripLabel,
          container: true,
          child: Row(
            children: [
              for (final (g, entries) in groups.values.indexed) ...[
                if (g > 0) const SizedBox(width: Space.m),
                Text(disciplineShortName(l, entries.first.$2.discipline),
                    style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(width: Space.xs + 2),
                for (final (i, p) in entries)
                  Padding(
                    key: p.key == page.key ? _selectedChip : null,
                    padding: const EdgeInsets.only(right: 3),
                    child: _StripBlock(
                      label: p.heat != null ? '${p.heatNumber}' : null,
                      tooltip: l.timesStripEntry(
                        disciplineName(l, p.discipline),
                        p.heat != null
                            ? l.heatLabel(p.heatNumber)
                            : (entries.length > 1 ? l.heatsUnassignedTitle : l.timesRegistered),
                      ),
                      current: p.key == page.key,
                      complete: complete[i] == '1',
                      onTap: () => _open(p.key),
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }

  /// How many of [swimmers] have a result.
  Widget _progress(Int64 disciplineId, List<Participant> swimmers) => Consumer(
        builder: (context, ref, _) {
          final entered = ref.watch(resultsProvider(widget.competitionId)
              .select((r) => swimmers.where((p) => r.value?.has(p.id, disciplineId) ?? false).length));
          final theme = Theme.of(context);
          return Text(
            context.l10n.timesEntered(entered, swimmers.length),
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontFeatures: tabularFigures),
          );
        },
      );

  /// Rebuilt only when its own swimmer's result changes. One line high, two
  /// with the reason of a disqualification.
  Widget _row(Discipline d, _Row row, Roster roster) {
    return Consumer(
      builder: (context, ref, _) {
        final theme = Theme.of(context);
        final l = context.l10n;
        final muted = theme.textTheme.bodyMedium
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontFeatures: tabularFigures);
        final swimmer = row.swimmer;
        final result = swimmer == null
            ? null
            : ref.watch(resultsProvider(widget.competitionId).select((r) => r.value?.of(d.id, swimmer.id)));
        final reason = result?.dsqReason ?? '';

        return _FocusMarker(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              children: [
                SizedBox(
                  width: 52,
                  child: Center(child: row.lane == null ? null : LaneTile(row.lane!, size: 28)),
                ),
                if (swimmer == null)
                  Expanded(child: Text(l.laneFree, style: muted))
                else ...[
                  Expanded(
                    flex: 3,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(participantName(swimmer),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
                        if (reason.isNotEmpty)
                          Text(reason,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                      ],
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(roster.club(swimmer.clubId)?.name ?? '',
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
                  ),
                  SizedBox(width: 48, child: Text('${swimmer.birthYear}', style: muted)),
                  SizedBox(
                    width: 130,
                    child: ResultField(
                      key: _field(d.id, swimmer.id),
                      result: result,
                      label: l.resultFieldLabel(fullName(swimmer)),
                      confirm: (entry) => _confirm(d, swimmer, roster, entry),
                      onSave: (entry) => _save(d.id, swimmer, entry),
                      onSubmitted: () => _focusNext(swimmer.id),
                    ),
                  ),
                  _statusMenu(d, swimmer, result),
                ],
                const SizedBox(width: Space.s),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statusMenu(Discipline d, Participant p, Result? result) {
    final l = context.l10n;
    MenuItemButton status(String label, ResultStatus status) => MenuItemButton(
          onPressed: () => _save(d.id, p, (status: status, timeMs: 0)),
          child: Text(label),
        );
    return MenuAnchor(
      builder: (context, controller, _) => IconButton(
        tooltip: l.resultMenu(fullName(p)),
        visualDensity: VisualDensity.compact,
        icon: const Icon(Icons.more_vert),
        onPressed: () => controller.isOpen ? controller.close() : controller.open(),
      ),
      menuChildren: [
        status(l.statusDns, ResultStatus.RESULT_STATUS_DNS),
        status(l.statusDnf, ResultStatus.RESULT_STATUS_DNF),
        MenuItemButton(onPressed: () => _disqualify(d, p, result), child: Text(l.statusDsq)),
        MenuItemButton(
          onPressed: result == null ? null : () => _save(d.id, p, null),
          child: Text(l.resultClear),
        ),
      ],
    );
  }
}

/// A heat in the running order: complete (green, a check), current (rope
/// yellow) or open (outlined). [label] null: swimmers without a heat, dashed.
class _StripBlock extends StatelessWidget {
  const _StripBlock({
    required this.label,
    required this.tooltip,
    required this.current,
    required this.complete,
    required this.onTap,
  });

  final String? label;
  final String tooltip;
  final bool current;
  final bool complete;
  final VoidCallback onTap;

  static const size = 28.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = theme.extension<StatusColors>()!;
    final (Color fill, Color ink, Color? edge) = current
        ? (status.now, status.onNow, null)
        : complete
            ? (status.successContainer, status.onSuccessContainer, null)
            : (Colors.transparent, scheme.onSurfaceVariant, scheme.outline);
    final radius = BorderRadius.circular(4);
    final Widget content = complete && !current
        ? Icon(Icons.check, size: 16, color: ink)
        : label == null
            ? Icon(Icons.more_horiz, size: 16, color: ink)
            : Text(label!,
                style: theme.textTheme.labelLarge
                    ?.copyWith(color: ink, fontWeight: FontWeight.w600, fontFeatures: tabularFigures));
    // The tooltip is the label for screen readers too.
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        selected: current,
        child: Material(
          color: fill,
          shape: label == null && edge != null
              ? _DashedBorder(color: edge, radius: radius)
              : RoundedRectangleBorder(
                  borderRadius: radius, side: edge == null ? BorderSide.none : BorderSide(color: edge)),
          child: InkWell(
            onTap: onTap,
            customBorder: RoundedRectangleBorder(borderRadius: radius),
            child: SizedBox.square(dimension: size, child: Center(child: content)),
          ),
        ),
      ),
    );
  }
}

/// A dashed outline: swimmers waiting for a heat.
class _DashedBorder extends ShapeBorder {
  const _DashedBorder({required this.color, required this.radius});

  final Color color;
  final BorderRadius radius;

  @override
  EdgeInsetsGeometry get dimensions => const EdgeInsets.all(1);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => getOuterPath(rect.deflate(1));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => Path()..addRRect(radius.toRRect(rect));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()..addRRect(radius.toRRect(rect.deflate(0.5)));
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 6) {
        canvas.drawPath(metric.extractPath(d, d + 3), paint);
      }
    }
  }

  @override
  ShapeBorder scale(double t) => this;
}

/// Marks the row that has the cursor with a rope-yellow edge.
class _FocusMarker extends StatefulWidget {
  const _FocusMarker({required this.child});

  final Widget child;

  @override
  State<_FocusMarker> createState() => _FocusMarkerState();
}

class _FocusMarkerState extends State<_FocusMarker> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final now = Theme.of(context).extension<StatusColors>()!.now;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: _focused ? now : Colors.transparent, width: 4)),
        ),
        child: widget.child,
      ),
    );
  }
}

/// Asks for the reason of a disqualification; pops it, or null on cancel.
class _DsqDialog extends StatefulWidget {
  const _DsqDialog({required this.name, required this.reason});

  final String name;
  final String reason;

  @override
  State<_DsqDialog> createState() => _DsqDialogState();
}

class _DsqDialogState extends State<_DsqDialog> {
  late final _reason = TextEditingController(text: widget.reason);

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _submit() => Navigator.of(context).pop(_reason.text.trim());

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.dsqTitle(widget.name)),
      content: SizedBox(
        width: 420,
        child: TextField(
          controller: _reason,
          autofocus: true,
          maxLength: maxReasonLength,
          decoration: InputDecoration(labelText: l.dsqReason),
          onSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionCancel)),
        FilledButton(onPressed: _submit, child: Text(l.dsqAction)),
      ],
    );
  }
}
