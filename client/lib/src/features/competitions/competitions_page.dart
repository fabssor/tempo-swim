import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/dates.dart';
import '../../l10n/l10n.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/layout.dart';
import '../../widgets/messages.dart';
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
    final input = await showDialog<CompetitionInput>(
      context: context,
      builder: (_) => CompetitionDialog(
          initial: CompetitionInput(name: c.name, date: c.date, location: c.location),
          onDelete: () => _delete(context, ref, c)),
    );
    if (input == null) return;
    try {
      await ref
          .read(competitionsProvider.notifier)
          .updateDetails(c.id, name: input.name, date: input.date, location: input.location);
    } catch (e) {
      if (context.mounted) showError(context, context.l10n.errorSaveCompetition, e);
    }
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
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        for (var i = 0; i < list.length; i++) ...[
                          if (i > 0) const Divider(),
                          _CompetitionTile(
                            key: ValueKey(list[i].id),
                            competition: list[i],
                            onOpen: () => Navigator.of(context).push(CompetitionPage.route(list[i].id)),
                            onEdit: () => _edit(pageContext, ref, list[i]),
                          ),
                        ],
                      ],
                    ),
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

class _CompetitionTile extends StatelessWidget {
  const _CompetitionTile({super.key, required this.competition, required this.onOpen, required this.onEdit});

  final Competition competition;
  final VoidCallback onOpen;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final c = competition;
    return ListTile(
      shape: const RoundedRectangleBorder(),
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.xs),
      leading: ExcludeSemantics(
        child: CircleAvatar(
          backgroundColor: theme.colorScheme.secondaryContainer,
          foregroundColor: theme.colorScheme.onSecondaryContainer,
          child: const Icon(Icons.pool),
        ),
      ),
      title: Text(c.name, style: theme.textTheme.titleMedium),
      subtitle: Wrap(
        spacing: Space.m,
        children: [
          _Meta(icon: Icons.event_outlined, text: c.date.isEmpty ? context.l10n.competitionNoDate : formatIsoDate(context.l10n, c.date), style: muted),
          if (c.location.isNotEmpty) _Meta(icon: Icons.place_outlined, text: c.location, style: muted),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          OutlinedButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
            label: Text(context.l10n.competitionEdit),
          ),
          const SizedBox(width: Space.m),
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: onOpen,
    );
  }
}

/// Small icon + text pair; the icon is decorative.
class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text, this.style});

  final IconData icon;
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Icon(icon, size: 16, color: style?.color)),
        const SizedBox(width: Space.xs),
        Flexible(child: Text(text, style: style)),
      ],
    );
  }
}
