import 'dart:async';

import 'package:fixnum/fixnum.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/disciplines.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../widgets/async_value_view.dart';
import '../competition/competition_provider.dart';
import '../participants/participants_provider.dart';
import 'full_screen.dart';
import 'ranking_view.dart';
import 'results_provider.dart';

/// What the scoreboard shows.
enum _Mode { latest, discipline, overall }

/// The results for an audience: full screen, large dark text, updated live. A
/// list longer than the screen scrolls through by itself. F11 leaves and
/// enters full screen, Escape closes the scoreboard.
class ScoreboardPage extends ConsumerStatefulWidget {
  const ScoreboardPage({super.key, required this.competitionId});

  final Int64 competitionId;

  static Route<void> route(Int64 competitionId) =>
      MaterialPageRoute(builder: (_) => ScoreboardPage(competitionId: competitionId));

  @override
  ConsumerState<ScoreboardPage> createState() => _ScoreboardPageState();
}

class _ScoreboardPageState extends ConsumerState<ScoreboardPage> {
  static const _textScale = 1.5;
  static const _pageTime = Duration(seconds: 8);

  _Mode _mode = _Mode.latest;
  Int64? _disciplineId;

  final _scroll = ScrollController();
  late final Timer _timer;

  late final FullScreen _window = ref.read(fullScreenProvider);

  /// Restored when the scoreboard closes.
  late final bool _wasFullScreen;
  bool _fullScreen = true;

  @override
  void initState() {
    super.initState();
    _wasFullScreen = _window.isOn;
    _window.set(true);
    _timer = Timer.periodic(_pageTime, (_) => _turnPage());
  }

  @override
  void dispose() {
    _timer.cancel();
    _window.set(_wasFullScreen);
    _scroll.dispose();
    super.dispose();
  }

  /// Moves on by almost a window height; back to the top after the end.
  void _turnPage() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.maxScrollExtent <= 0) return;
    final next = position.pixels >= position.maxScrollExtent - 1
        ? 0.0
        : (position.pixels + position.viewportDimension * 0.85).clamp(0.0, position.maxScrollExtent);
    _scroll.animateTo(next, duration: const Duration(milliseconds: 700), curve: Curves.easeInOut);
  }

  void _toggleFullScreen() {
    setState(() => _fullScreen = !_fullScreen);
    _window.set(_fullScreen);
  }

  void _show(_Mode mode, [Int64? disciplineId]) {
    setState(() {
      _mode = mode;
      _disciplineId = disciplineId;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final setup = ref.watch(competitionProvider(widget.competitionId));
    final roster = ref.watch(rosterProvider(widget.competitionId));
    final results = ref.watch(resultsProvider(widget.competitionId));
    final media = MediaQuery.of(context);

    return Theme(
      data: AppTheme.dark(),
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.of(context).maybePop(),
          const SingleActivator(LogicalKeyboardKey.f11): _toggleFullScreen,
        },
        child: Focus(
          autofocus: true,
          child: MediaQuery(
            data: media.copyWith(textScaler: const TextScaler.linear(_textScale)),
            child: Scaffold(
              body: AsyncValueView(
                value: setup,
                onRetry: () => ref.invalidate(competitionProvider(widget.competitionId)),
                builder: (setup) => AsyncValueView(
                  value: roster,
                  onRetry: () => ref.invalidate(rosterProvider(widget.competitionId)),
                  builder: (roster) => AsyncValueView(
                    value: results,
                    onRetry: () => ref.invalidate(resultsProvider(widget.competitionId)),
                    builder: (results) => _content(setup, roster, results),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(CompetitionSetup setup, Roster roster, CompetitionResults results) {
    final disciplines = setup.disciplines;
    final wanted = _mode == _Mode.discipline ? _disciplineId : results.latestDisciplineId;
    final discipline = disciplines.where((d) => d.id == wanted).firstOrNull ?? disciplines.firstOrNull;
    final shown = _mode == _Mode.overall ? null : discipline?.id;

    // Builder: the text styles of the dark theme.
    return Builder(builder: (context) {
      final l = context.l10n;
      final theme = Theme.of(context);
      final title = setup.deleted
          ? l.competitionDeletedTitle
          : shown == null
              ? l.resultsOverall
              : disciplineName(l, discipline!);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(Space.m),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(setup.competition.name,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium
                              ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      Semantics(
                        header: true,
                        child: Text(title, overflow: TextOverflow.ellipsis, style: theme.textTheme.headlineMedium),
                      ),
                    ],
                  ),
                ),
                _viewMenu(context, disciplines),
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
          const Divider(height: 1),
          if (!setup.deleted)
            Expanded(
              child: SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsets.all(Space.l),
                child: RankingView(
                    setup: setup, roster: roster, results: results, disciplineId: shown, showPending: false),
              ),
            ),
        ],
      );
    });
  }

  Widget _viewMenu(BuildContext context, List<Discipline> disciplines) {
    final l = context.l10n;
    Widget item(String label, bool selected, VoidCallback onPressed) => MenuItemButton(
          leadingIcon: Icon(Icons.check, color: selected ? null : Colors.transparent),
          onPressed: onPressed,
          child: Text(label),
        );
    return MenuAnchor(
      builder: (context, controller, _) => OutlinedButton.icon(
        onPressed: () => controller.isOpen ? controller.close() : controller.open(),
        icon: const Icon(Icons.visibility_outlined),
        label: Text(l.scoreboardView),
      ),
      menuChildren: [
        item(l.scoreboardFollow, _mode == _Mode.latest, () => _show(_Mode.latest)),
        for (final d in disciplines)
          item(disciplineName(l, d), _mode == _Mode.discipline && _disciplineId == d.id,
              () => _show(_Mode.discipline, d.id)),
        item(l.resultsOverall, _mode == _Mode.overall, () => _show(_Mode.overall)),
      ],
    );
  }
}
