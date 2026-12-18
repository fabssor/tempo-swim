import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/age_groups.dart';
import '../../domain/dates.dart';
import '../../domain/heats.dart';
import '../../domain/participants.dart';
import '../competition/competition_provider.dart';
import '../heats/heats_provider.dart';
import '../participants/participants_provider.dart';
import '../results/results_provider.dart';
import '../../l10n/l10n.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/layout.dart';
import '../../widgets/messages.dart';
import '../../widgets/plain_table.dart';
import '../competition/competition_page.dart';
import 'competition_dialog.dart';
import 'competitions_provider.dart';

class CompetitionsPage extends ConsumerWidget {
  const CompetitionsPage({super.key});

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final input = await showDialog<CompetitionInput>(
      context: context,
      builder: (_) => const CompetitionDialog(),
    );
    if (input == null) return;
    try {
      final created = await ref
          .read(competitionsProvider.notifier)
          .create(name: input.name, date: input.date, location: input.location);
      if (context.mounted) {
        // Continue with the setup (disciplines, age groups).
        await Navigator.of(context).push(CompetitionPage.route(created.id));
      }
    } catch (e) {
      if (context.mounted) showError(context, context.l10n.errorCreateCompetition, e);
    }
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, Competition c) async {
    var initial = CompetitionInput(name: c.name, date: c.date, location: c.location);
    while (true) {
      if (!context.mounted) return;
      final input = await showDialog<CompetitionInput>(
        context: context,
        builder: (_) => CompetitionDialog(initial: initial, onDelete: () => _delete(context, ref, c)),
      );
      if (input == null || !context.mounted) return;
      final l = context.l10n;
      try {
        switch (await _checkDate(ref, c, input.date)) {
          case _Refused(:final message):
            // Plain reason, then the dialog again with what was entered.
            showError(context, l.errorSaveCompetition, message(l));
            initial = input;
            continue;
          case _LanesLost(:final count):
            if (!context.mounted ||
                !await confirm(context,
                    title: l.lanesLostTitle,
                    message: l.lanesLostMessage(count),
                    action: l.actionSave,
                    icon: Icons.edit_outlined)) {
              return;
            }
          case _Fine():
        }
        await ref
            .read(competitionsProvider.notifier)
            .updateDetails(c.id, name: input.name, date: input.date, location: input.location);
        return;
      } catch (e) {
        if (context.mounted) showError(context, l.errorSaveCompetition, e);
        return;
      }
    }
  }

  /// What a changed [date] does to the setup. Only a changed year matters
  /// (ages, so categories, depend on it); the server decides the same way.
  Future<_DateCheck> _checkDate(WidgetRef ref, Competition c, String date) async {
    final changed = c.deepCopy()..date = date;
    if (referenceYear(changed) == referenceYear(c)) return const _Fine();
    if (c.started) return _Refused((l) => l.competitionYearLocked);
    final setup = await ref.read(competitionProvider(c.id).future);
    final participants = (await ref.read(rosterProvider(c.id).future)).participants;
    final heats = await ref.read(heatsProvider(c.id).future);
    final results = await ref.read(resultsProvider(c.id).future);
    final stake = timesAtStake(
      before: setup.competition,
      after: changed,
      participants: participants,
      disciplines: setup.disciplines,
      heatsOf: heats.of,
      hasTime: results.has,
    );
    if (stake.isNotEmpty) {
      final names = stake.map(fullName).join(', ');
      return _Refused((l) => l.competitionYearTimes(names));
    }
    final lost = lanesLost(
      competition: changed,
      disciplines: setup.disciplines,
      participants: participants,
      heatsOf: heats.of,
    );
    return lost > 0 ? _LanesLost(lost) : const _Fine();
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Competition c) async {
    final l = context.l10n;
    final ok = await confirm(context,
        title: l.competitionDeleteTitle,
        message: l.competitionDeleteMessage(c.name),
        action: l.competitionDeleteAction);
    if (!ok) return;
    try {
      await ref.read(competitionsProvider.notifier).delete(c.id);
    } catch (e) {
      if (context.mounted) showError(context, l.errorDeleteCompetition, e);
    }
  }

  /// Name, Date, Location (ui-review 6.6). A click on a row opens the
  /// competition; "Edit competition" stays a visible button (requirements §5.1).
  Widget _table(BuildContext context, BuildContext pageContext, WidgetRef ref, List<Competition> list) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final detail = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return PlainTable(
      rowHeight: 52,
      columns: [
        PlainColumn(l.columnName, flex: 3, minWidth: 200),
        PlainColumn(l.columnDate, width: 150),
        PlainColumn(l.columnLocation, flex: 2, minWidth: 140),
        const PlainColumn('', flex: 2, minWidth: 160, end: true),
      ],
      rows: [
        for (final c in list)
          PlainRow(
            merge: false,
            onTap: () => Navigator.of(context).push(CompetitionPage.route(c.id)),
            [
              Text(c.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
              Text(c.date.isEmpty ? l.competitionNoDate : formatIsoDate(l, c.date), style: detail),
              Text(c.location, maxLines: 1, overflow: TextOverflow.ellipsis, style: detail),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: TextButton.icon(
                      onPressed: () => _edit(pageContext, ref, c),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: Text(l.competitionEdit, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                  const SizedBox(width: Space.xs),
                  ExcludeSemantics(child: Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The list builders below have their own context, which may be gone by
    // the time a dialog closes.
    final pageContext = context;
    final competitions = ref.watch(competitionsProvider);
    final l = context.l10n;

    return AppShell(
      entries: [
        SidebarEntry(icon: Icons.emoji_events_outlined, label: l.competitionsTitle, selected: true, onTap: () {}),
      ],
      body: AsyncValueView(
        value: competitions,
        onRetry: () => ref.invalidate(competitionsProvider),
        builder: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.emoji_events_outlined,
              title: l.competitionsEmptyTitle,
              message: l.competitionsEmptyMessage,
              action: FilledButton.icon(
                onPressed: () => _create(context, ref),
                icon: const Icon(Icons.add),
                label: Text(l.competitionNew),
              ),
            );
          }
          return SectionPage(
            title: l.competitionsTitle,
            subtitle: l.competitionsCount(list.length),
            actions: [
              FilledButton.icon(
                onPressed: () => _create(context, ref),
                icon: const Icon(Icons.add),
                label: Text(l.competitionNew),
              ),
            ],
            child: ListView(
              padding: pagePadding(context, top: Space.s),
              children: [
                ContentWidth(
                  child: Card(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    child: _table(context, pageContext, ref, list),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

sealed class _DateCheck {
  const _DateCheck();
}

class _Fine extends _DateCheck {
  const _Fine();
}

/// The change is refused; [message] is the plain reason.
class _Refused extends _DateCheck {
  const _Refused(this.message);

  final String Function(AppLocalizations l) message;
}

class _LanesLost extends _DateCheck {
  const _LanesLost(this.count);

  final int count;
}
