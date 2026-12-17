import 'dart:async';
import 'dart:math' as math;

import 'package:fixnum/fixnum.dart';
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
import '../../widgets/time_text.dart';
import '../competition/competition_provider.dart';
import '../heats/heats_provider.dart';
import '../participants/participants_provider.dart';
import 'full_screen.dart';
import 'results_provider.dart';

/// What the scoreboard shows.
enum ScoreboardMode {
  /// The latest results, then the next heats, and again.
  alternate,

  /// The discipline of the latest result.
  latest,

  /// The start lists of the next heats (requirements §5.7).
  nextHeats,

  /// One discipline, chosen in the menu.
  discipline,

  /// The overall ranking.
  overall,
}

/// The public screen (ui-review §6.3, §6.4): full screen, white type on Lane
/// line sized to the room, updated live, no controls. Results come in pages of
/// whole rows; by default the scoreboard alternates between the latest results
/// and the next heats. Moving the mouse or pressing a key shows the controls
/// for a few seconds; F11 leaves and enters full screen, Escape closes it.
class ScoreboardPage extends ConsumerStatefulWidget {
  const ScoreboardPage({super.key, required this.competitionId});

  final Int64 competitionId;

  static Route<void> route(Int64 competitionId) =>
      MaterialPageRoute(builder: (_) => ScoreboardPage(competitionId: competitionId));

  @override
  ConsumerState<ScoreboardPage> createState() => _ScoreboardPageState();
}

class _ScoreboardPageState extends ConsumerState<ScoreboardPage> {
  static const _pageTime = Duration(seconds: 8);

  /// How many turns of [_pageTime] the next heats stay when alternating.
  static const _heatTurns = 2;
  static const _controlsTime = Duration(seconds: 3);

  ScoreboardMode _mode = ScoreboardMode.alternate;
  Int64? _disciplineId;

  /// The page of results shown.
  int _page = 0;

  /// Alternating: turns left on the next heats; 0 while results are shown.
  int _heatTurnsLeft = 0;

  // As of the last build: what the timer turns through.
  int _pageCount = 1;
  bool _hasResults = false;
  bool _hasNextHeats = false;

  late final Timer _timer;
  Timer? _hideTimer;
  bool _controlsShown = false;
  final _menu = MenuController();

  late final FullScreen _window = ref.read(fullScreenProvider);

  /// Restored when the scoreboard closes.
  late final bool _wasFullScreen;
  bool _fullScreen = true;

  Int64 get _id => widget.competitionId;

  @override
  void initState() {
    super.initState();
    _wasFullScreen = _window.isOn;
    _window.set(true);
    _timer = Timer.periodic(_pageTime, (_) => _turn());
  }

  @override
  void dispose() {
    _timer.cancel();
    _hideTimer?.cancel();
    _window.set(_wasFullScreen);
    super.dispose();
  }

  void _turn() => setState(() {
        if (_mode != ScoreboardMode.alternate) {
          _page = _page + 1 < _pageCount ? _page + 1 : 0;
        } else if (_heatTurnsLeft > 0) {
          _heatTurnsLeft--;
          if (_heatTurnsLeft == 0) _page = 0;
        } else if (_page + 1 < _pageCount) {
          _page++;
        } else if (_hasNextHeats && _hasResults) {
          _heatTurnsLeft = _heatTurns;
        } else {
          _page = 0;
        }
      });

  void _showControls() {
    _hideTimer?.cancel();
    _hideTimer = Timer(_controlsTime, _hideControls);
    if (!_controlsShown) setState(() => _controlsShown = true);
  }

  void _hideControls() {
    if (!mounted) return;
    // Not while the operator is choosing a view.
    if (_menu.isOpen) {
      _hideTimer = Timer(_controlsTime, _hideControls);
      return;
    }
    setState(() => _controlsShown = false);
  }

  void _toggleFullScreen() {
    setState(() => _fullScreen = !_fullScreen);
    _window.set(_fullScreen);
  }

  void _show(ScoreboardMode mode, [Int64? disciplineId]) => setState(() {
        _mode = mode;
        _disciplineId = disciplineId;
        _page = 0;
        _heatTurnsLeft = 0;
      });

  @override
  Widget build(BuildContext context) {
    final setup = ref.watch(competitionProvider(_id));
    final roster = ref.watch(rosterProvider(_id));
    final results = ref.watch(resultsProvider(_id));
    final heats = ref.watch(heatsProvider(_id));

    return Theme(
      data: AppTheme.scoreboard(),
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.of(context).maybePop(),
          const SingleActivator(LogicalKeyboardKey.f11): _toggleFullScreen,
        },
        child: Focus(
          autofocus: true,
          onKeyEvent: (_, event) {
            if (event is KeyDownEvent) _showControls();
            return KeyEventResult.ignored;
          },
          child: MouseRegion(
            onHover: (_) => _showControls(),
            child: MediaQuery.withNoTextScaling(
              child: Scaffold(
                body: AsyncValueView(
                  value: setup,
                  onRetry: () => ref.invalidate(competitionProvider(_id)),
                  builder: (setup) => AsyncValueView(
                    value: roster,
                    onRetry: () => ref.invalidate(rosterProvider(_id)),
                    builder: (roster) => AsyncValueView(
                      value: results,
                      onRetry: () => ref.invalidate(resultsProvider(_id)),
                      builder: (results) => AsyncValueView(
                        value: heats,
                        onRetry: () => ref.invalidate(heatsProvider(_id)),
                        // The context below the scoreboard theme.
                        builder: (heats) => LayoutBuilder(
                          builder: (context, box) => Stack(
                            children: [
                              Positioned.fill(child: _board(context, box, setup, roster, results, heats)),
                              Positioned(top: 0, right: 0, child: _controls(context, setup.disciplines)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _board(BuildContext context, BoxConstraints box, CompetitionSetup setup, Roster roster,
      CompetitionResults results, CompetitionHeats heats) {
    final l = context.l10n;
    // One row of results; everything else is sized from it.
    final unit = math.max(box.maxHeight / 14, 32.0);
    final s = _Sizes(unit);
    if (setup.deleted) {
      return _Frame(s: s, competition: setup.competition.name, title: l.competitionDeletedTitle, child: const SizedBox());
    }
    final pages = timeEntryPages(setup.disciplines, heats.of, roster.registeredFor);
    final upcoming = upcomingHeats(pages, results.has);
    final shown = _results(setup, roster, results, pages);
    _hasNextHeats = upcoming.isNotEmpty;
    _hasResults = shown.bands.isNotEmpty;

    final heatsShown = switch (_mode) {
      ScoreboardMode.nextHeats => true,
      ScoreboardMode.alternate => upcoming.isNotEmpty && (_heatTurnsLeft > 0 || !_hasResults),
      _ => false,
    };
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final Widget frame;
    if (heatsShown) {
      _pageCount = 1;
      frame = _nextHeats(context, s, setup, pages, upcoming, box.maxHeight);
    } else {
      // Whole rows only: what fits below the header and above the page number.
      final slots = math.max(2, ((box.maxHeight - s.header - s.footer - 2 * s.pad) / unit).floor());
      final paged = _paginate(shown.bands, slots);
      _pageCount = math.max(1, paged.length);
      if (_page >= _pageCount) _page = 0;
      frame = _Frame(
        s: s,
        competition: setup.competition.name,
        title: shown.title,
        trailing: shown.latest == null ? null : _Latest(s: s, text: shown.latest!),
        footer: paged.length > 1 ? l.scoreboardPage(_page + 1, paged.length) : null,
        child: paged.isEmpty
            ? Center(child: Text(l.resultsNone, style: s.name.copyWith(color: _muted(context))))
            : _ResultsPage(s: s, slices: paged[_page]),
      );
    }
    return AnimatedSwitcher(
      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 400),
      child: KeyedSubtree(key: ValueKey((heatsShown, _page, _mode, _disciplineId)), child: frame),
    );
  }

  /// The ranking shown, as bands of rows.
  _Results _results(CompetitionSetup setup, Roster roster, CompetitionResults results, List<TimeEntryPage> pages) {
    final l = context.l10n;
    final disciplines = setup.disciplines;
    final competition = setup.competition;
    final overall = _mode == ScoreboardMode.overall;
    final wanted = _mode == ScoreboardMode.discipline ? _disciplineId : results.latestDisciplineId;
    final discipline =
        overall ? null : disciplines.where((d) => d.id == wanted).firstOrNull ?? disciplines.firstOrNull;
    if (disciplines.isEmpty) return _Results(l.resultsNone, null, const []);

    // The heat of the latest result: its swimmers' rows are marked.
    final last = results.latest(discipline?.id);
    final lastPage = last == null ? null : pageOf(pages, last.disciplineId, last.participantId);
    String? latest;
    var marked = <Int64>{};
    if (last != null) {
      final swimmer = roster.participant(last.participantId);
      final heat = lastPage?.heat;
      final what = heat != null
          ? l.scoreboardHeatCategory(heat.number, heatCategory(competition, heat).label(l))
          : (swimmer == null ? null : categoryOf(competition, swimmer)?.label(l));
      final lastDiscipline = disciplines.where((d) => d.id == last.disciplineId).firstOrNull;
      if (what != null) {
        latest = l.scoreboardLatest(
            overall && lastDiscipline != null ? l.scoreboardInDiscipline(disciplineName(l, lastDiscipline), what) : what);
      }
      marked = heat != null ? {for (final p in lastPage!.swimmers) p.id} : {last.participantId};
    }

    String club(Participant p) => roster.club(p.clubId)?.name ?? '';
    final List<(Category?, List<_Row>)> columns;
    if (discipline != null) {
      columns = [
        for (final ranking in rankDiscipline(competition, discipline.id, roster.participants, results.all))
          (
            ranking.category,
            [
              for (final row in ranking.rows)
                if (row.result case final result?)
                  _Row(
                    name: participantName(row.participant),
                    club: club(row.participant),
                    rank: row.rank,
                    value: resultText(result),
                    // On the public screen every status is muted, also DSQ.
                    tone: result.status == ResultStatus.RESULT_STATUS_OK ? TimeTone.normal : TimeTone.muted,
                    below: row.gapMs == null ? null : formatGap(row.gapMs!),
                    latest: marked.contains(row.participant.id),
                  ),
            ],
          ),
      ];
    } else {
      columns = [
        for (final ranking in rankOverall(competition, disciplines, roster.participants, results.all))
          (
            ranking.category,
            [
              for (final row in ranking.rows)
                if (row.done > 0 || row.out)
                  _Row(
                    name: participantName(row.participant),
                    club: club(row.participant),
                    rank: row.rank,
                    value: row.out
                        ? resultText(row.results.firstWhere((r) => r != null && r.status != ResultStatus.RESULT_STATUS_OK)!)
                        : formatTime(row.totalMs!),
                    tone: row.complete ? TimeTone.normal : TimeTone.muted,
                    below: row.gapMs != null
                        ? formatGap(row.gapMs!)
                        : (!row.complete && !row.out ? l.resultsDoneOf(row.done, row.results.length) : null),
                    latest: marked.contains(row.participant.id),
                  ),
            ],
          ),
      ];
    }

    // One band per age group: female on the left, male on the right, also
    // when only one of them has results; without an age group on the left.
    final bands = <_Band>[];
    for (final (category, rows) in columns) {
      if (rows.isEmpty) continue;
      final side = category?.gender == Gender.GENDER_MALE ? 1 : 0;
      final column = (category?.label(l) ?? l.resultsNoCategory, rows);
      final band = bands.lastOrNull;
      if (category != null &&
          band != null &&
          band.ageGroupIndex == category.ageGroupIndex &&
          band.columns[side] == null) {
        band.columns[side] = column;
      } else {
        bands.add(_Band(category?.ageGroupIndex)..columns[side] = column);
      }
    }
    return _Results(discipline == null ? l.resultsOverall : disciplineName(l, discipline), latest, bands);
  }

  /// Fills pages with whole rows; a band that goes on to the next page
  /// repeats its header there.
  List<List<_Slice>> _paginate(List<_Band> bands, int slots) {
    final pages = <List<_Slice>>[];
    var page = <_Slice>[];
    var free = slots;
    for (final band in bands) {
      var from = 0;
      while (from < band.length) {
        // A header needs at least one row below it.
        if (free < 2) {
          pages.add(page);
          page = [];
          free = slots;
        }
        final take = math.min(free - 1, band.length - from);
        page.add(_Slice(band, from, from + take));
        free -= take + 1;
        from += take;
      }
    }
    if (page.isNotEmpty) pages.add(page);
    return pages;
  }

  Widget _nextHeats(BuildContext context, _Sizes s, CompetitionSetup setup, List<TimeEntryPage> pages,
      List<TimeEntryPage> upcoming, double height) {
    final l = context.l10n;
    final competition = setup.competition;
    if (upcoming.isEmpty) {
      return _Frame(
        s: s,
        competition: competition.name,
        title: l.scoreboardNextHeats,
        child: Center(child: Text(l.scoreboardNoNextHeats, style: s.name.copyWith(color: _muted(context)))),
      );
    }
    final next = upcoming.first;
    final heat = next.heat!;
    final count = pages.where((p) => p.discipline.id == next.discipline.id && p.heat != null).length;
    final then = upcoming.length > 1 ? upcoming[1] : null;
    String? thenText;
    if (then != null) {
      final what = l.scoreboardHeatCategory(then.heatNumber, heatCategory(competition, then.heat!).label(l));
      thenText = l.scoreboardThen(then.discipline.id == next.discipline.id
          ? what
          : l.scoreboardInDiscipline(disciplineName(l, then.discipline), what));
    }
    final lanes = [...next.heat!.lanes]..sort((a, b) => a.lane.compareTo(b.lane));
    final byId = {for (final p in next.swimmers) p.id: p};
    final roster = ref.read(rosterProvider(_id)).value;
    // The lane tiles are the largest element: swimmers look for their number.
    final available = height - s.header - s.footer - 2 * s.pad;
    final rowHeight = math.min(s.unit * 1.5, available / math.max(lanes.length, 1));
    return _Frame(
      s: s,
      competition: competition.name,
      title: disciplineName(l, next.discipline),
      trailing: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(l.timesHeatOf(heat.number, count), style: s.band.copyWith(color: Theme.of(context).colorScheme.onSurface)),
          SizedBox(width: s.unit * 0.5),
          Text(heatCategory(competition, heat).label(l), style: s.small.copyWith(color: _muted(context))),
        ],
      ),
      footer: thenText,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final entry in lanes)
            if (byId[entry.participantId] case final swimmer?)
              SizedBox(
                height: rowHeight,
                child: MergeSemantics(
                  child: Row(
                    children: [
                      Semantics(label: l.laneSemantic(entry.lane, fullName(swimmer)), child: LaneTile(entry.lane, size: rowHeight * 0.8)),
                      SizedBox(width: s.unit * 0.5),
                      Expanded(
                        child: Text(participantName(swimmer),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: s.name.copyWith(fontSize: rowHeight * 0.42)),
                      ),
                      SizedBox(width: s.unit * 0.5),
                      Flexible(
                        child: Text(roster?.club(swimmer.clubId)?.name ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: s.club.copyWith(fontSize: rowHeight * 0.3, color: _muted(context))),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Color _muted(BuildContext context) => Theme.of(context).colorScheme.onSurfaceVariant;

  /// Hidden from the audience: shown while the mouse moves or a key is pressed.
  Widget _controls(BuildContext context, List<Discipline> disciplines) {
    final l = context.l10n;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final current = switch (_mode) {
      ScoreboardMode.alternate => l.scoreboardAlternate,
      ScoreboardMode.latest => l.scoreboardFollow,
      ScoreboardMode.nextHeats => l.scoreboardNextHeats,
      ScoreboardMode.overall => l.resultsOverall,
      ScoreboardMode.discipline =>
        disciplines.where((d) => d.id == _disciplineId).map((d) => disciplineName(l, d)).firstOrNull ??
            l.scoreboardFollow,
    };
    Widget item(String label, bool selected, VoidCallback onPressed) => MenuItemButton(
          leadingIcon: Icon(Icons.check, color: selected ? null : Colors.transparent),
          onPressed: onPressed,
          child: Text(label),
        );
    return IgnorePointer(
      ignoring: !_controlsShown,
      child: AnimatedOpacity(
        opacity: _controlsShown ? 1 : 0,
        duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 200),
        child: Material(
          color: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
            borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(12)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(Space.m),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MenuAnchor(
                  controller: _menu,
                  builder: (context, controller, _) => OutlinedButton.icon(
                    onPressed: () => controller.isOpen ? controller.close() : controller.open(),
                    icon: const Icon(Icons.arrow_drop_down),
                    iconAlignment: IconAlignment.end,
                    label: Text(current),
                  ),
                  menuChildren: [
                    item(l.scoreboardAlternate, _mode == ScoreboardMode.alternate, () => _show(ScoreboardMode.alternate)),
                    item(l.scoreboardFollow, _mode == ScoreboardMode.latest, () => _show(ScoreboardMode.latest)),
                    item(l.scoreboardNextHeats, _mode == ScoreboardMode.nextHeats, () => _show(ScoreboardMode.nextHeats)),
                    const Divider(),
                    for (final d in disciplines)
                      item(disciplineName(l, d), _mode == ScoreboardMode.discipline && _disciplineId == d.id,
                          () => _show(ScoreboardMode.discipline, d.id)),
                    item(l.resultsOverall, _mode == ScoreboardMode.overall, () => _show(ScoreboardMode.overall)),
                  ],
                ),
                const SizedBox(width: Space.s),
                IconButton(
                  tooltip: _fullScreen ? l.scoreboardExitFullScreen : l.scoreboardFullScreen,
                  icon: Icon(_fullScreen ? Icons.fullscreen_exit : Icons.fullscreen),
                  onPressed: _toggleFullScreen,
                ),
                IconButton(
                  tooltip: l.scoreboardClose,
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Type and spacing of the scoreboard, from the height of one row of results
/// (at least 1/14 of the window).
class _Sizes {
  _Sizes(this.unit);

  final double unit;

  double get pad => unit * 0.5;
  double get header => unit * 1.5;
  double get footer => unit * 0.6;

  TextStyle get competition => TextStyle(fontFamily: AppTheme.bodyFont, fontWeight: FontWeight.w500, fontSize: unit * 0.3);
  TextStyle get title =>
      TextStyle(fontFamily: AppTheme.condensedFont, fontWeight: FontWeight.w600, fontSize: unit * 0.66, height: 1.1);
  TextStyle get band =>
      TextStyle(fontFamily: AppTheme.condensedFont, fontWeight: FontWeight.w600, fontSize: unit * 0.4, height: 1.1);
  TextStyle get place => TextStyle(
      fontFamily: AppTheme.condensedFont,
      fontWeight: FontWeight.w600,
      fontSize: unit * 0.48,
      height: 1.1,
      fontFeatures: tabularFigures);
  TextStyle get name => TextStyle(fontFamily: AppTheme.bodyFont, fontWeight: FontWeight.w500, fontSize: unit * 0.36, height: 1.15);
  TextStyle get club => TextStyle(fontFamily: AppTheme.bodyFont, fontWeight: FontWeight.w400, fontSize: unit * 0.25, height: 1.2);
  TextStyle get small => TextStyle(fontFamily: AppTheme.bodyFont, fontWeight: FontWeight.w500, fontSize: unit * 0.28);
  double get time => unit * 0.48;
  double get gap => unit * 0.26;
}

/// Header with the competition and what is shown, the [child], and a line at
/// the bottom.
class _Frame extends StatelessWidget {
  const _Frame({
    required this.s,
    required this.competition,
    required this.title,
    required this.child,
    this.trailing,
    this.footer,
  });

  final _Sizes s;
  final String competition;
  final String title;
  final Widget child;

  /// Right of the title, e.g. the latest heat.
  final Widget? trailing;

  /// Bottom right, e.g. the page number.
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s.unit * 0.6, vertical: s.pad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: s.header,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(competition,
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: s.competition.copyWith(color: scheme.onSurfaceVariant)),
                      Semantics(
                        header: true,
                        child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.title.copyWith(color: scheme.onSurface)),
                      ),
                    ],
                  ),
                ),
                if (trailing case final trailing?) ...[
                  SizedBox(width: s.unit),
                  Padding(padding: EdgeInsets.only(bottom: s.unit * 0.12), child: trailing),
                ],
              ],
            ),
          ),
          Divider(height: s.pad, thickness: 2, color: scheme.outlineVariant),
          Expanded(child: child),
          SizedBox(
            height: s.footer,
            child: footer == null
                ? null
                : Align(
                    alignment: Alignment.bottomRight,
                    child: Text(footer!, style: s.small.copyWith(color: scheme.onSurfaceVariant)),
                  ),
          ),
        ],
      ),
    );
  }
}

/// "Latest: heat 3, Female 10–11", with the yellow marker of its rows.
class _Latest extends StatelessWidget {
  const _Latest({required this.s, required this.text});

  final _Sizes s;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(width: s.unit * 0.12, height: s.unit * 0.42, color: context.statusColors.now),
          SizedBox(width: s.unit * 0.2),
          Text(text, style: s.small.copyWith(color: Theme.of(context).colorScheme.onSurface)),
        ],
      );
}

/// One swimmer on the board.
class _Row {
  const _Row({
    required this.name,
    required this.club,
    required this.rank,
    required this.value,
    required this.tone,
    this.below,
    this.latest = false,
  });

  final String name;
  final String club;
  final int? rank;

  /// The time, total or status word.
  final String value;
  final TimeTone tone;

  /// Under [value]: the gap to the swimmer ahead, or "2 of 3".
  final String? below;

  /// Swam in the latest heat.
  final bool latest;
}

/// The rankings of one age group: female on the left, male on the right.
class _Band {
  _Band(this.ageGroupIndex);

  final int? ageGroupIndex;
  final List<(String label, List<_Row> rows)?> columns = [null, null];

  int get length => columns.map((c) => c?.$2.length ?? 0).reduce(math.max);
}

/// Rows [from] to [to] of a band, below its header.
class _Slice {
  const _Slice(this.band, this.from, this.to);

  final _Band band;
  final int from;
  final int to;
}

/// What the results view shows.
class _Results {
  const _Results(this.title, this.latest, this.bands);

  final String title;
  final String? latest;
  final List<_Band> bands;
}

class _ResultsPage extends StatelessWidget {
  const _ResultsPage({required this.s, required this.slices});

  final _Sizes s;
  final List<_Slice> slices;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final slice in slices) ...[
          SizedBox(
            height: s.unit,
            child: _columns([
              for (final column in slice.band.columns)
                if (column case (final label, final rows) when slice.from < rows.length)
                  Container(
                  alignment: Alignment.bottomLeft,
                  padding: EdgeInsets.only(bottom: s.unit * 0.12),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: scheme.outlineVariant))),
                  child: Semantics(
                    header: true,
                    child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.band.copyWith(color: scheme.onSurface)),
                  ),
                )
                else
                  const SizedBox(),
            ]),
          ),
          for (var i = slice.from; i < slice.to; i++)
            SizedBox(
              height: s.unit,
              child: _columns([
                for (final column in slice.band.columns)
                  if (column != null && i < column.$2.length) _RowView(s: s, row: column.$2[i]) else const SizedBox(),
              ]),
            ),
        ],
      ],
    );
  }

  /// The two sides, with room between them. Half the width keeps the time
  /// close to the name.
  Widget _columns(List<Widget> children) => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) SizedBox(width: s.unit),
            Expanded(child: child),
          ],
        ],
      );
}

class _RowView extends StatelessWidget {
  const _RowView({required this.s, required this.row});

  final _Sizes s;
  final _Row row;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = row.tone == TimeTone.normal ? scheme.onSurface : scheme.onSurfaceVariant;
    final place = s.unit * 1.1;
    final space = s.unit * 0.4;
    // Place, name and time on one baseline; club and gap on the next.
    Widget line(List<Widget> children) =>
        Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: children);
    return MergeSemantics(
      child: Row(
        children: [
          // The latest heat: the yellow marker of "now".
          Container(width: s.unit * 0.1, height: s.unit * 0.7, color: row.latest ? context.statusColors.now : null),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                line([
                  SizedBox(
                    width: place,
                    child: Text(row.rank?.toString() ?? '', textAlign: TextAlign.end, style: s.place.copyWith(color: ink)),
                  ),
                  SizedBox(width: space),
                  Expanded(
                    child: Text(row.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: s.name.copyWith(color: ink)),
                  ),
                  SizedBox(width: space),
                  TimeText(row.value, size: s.time, tone: row.tone),
                ]),
                line([
                  SizedBox(width: place + space),
                  Expanded(
                    child: Text(row.club,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: s.club.copyWith(color: scheme.onSurfaceVariant)),
                  ),
                  SizedBox(width: space),
                  // Also when empty: every row has the same height.
                  TimeText(row.below ?? '', size: s.gap, tone: TimeTone.muted),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
