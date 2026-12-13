import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../connection/local_server.dart';
import '../../connection/server_connection.dart';
import '../../domain/dates.dart';
import '../../l10n/l10n.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../theme/app_theme.dart';
import '../../widgets/async_value_view.dart';
import '../../widgets/connection_status_chip.dart';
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(connectionProvider.select((c) => c.info));
    final local = ref.watch(connectionProvider.select((c) => c.local));
    final competitions = ref.watch(competitionsProvider);
    final hasCompetitions = competitions.value?.isNotEmpty ?? false;
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final l = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.competitionsTitle),
        actions: [
          if (local != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.m),
              child: Center(child: _LocalAccessLabel(local: local, wide: wide)),
            )
          else if (info != null && wide)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.m),
              child: Center(child: Text('${info.serverName} · v${info.version}', style: muted)),
            ),
          // Only this computer uses local data that is not shared: nothing to sync.
          if (local == null || local.shareOnNetwork) ...[
            const ConnectionStatusChip(),
            const SizedBox(width: Space.s),
          ],
          IconButton(
            tooltip: local != null ? l.competitionsCloseLocal : l.competitionsDisconnect,
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(connectionProvider.notifier).disconnect(),
          ),
          const SizedBox(width: Space.s),
        ],
      ),
      floatingActionButton: hasCompetitions
          ? FloatingActionButton.extended(
              onPressed: () => _create(context, ref),
              icon: const Icon(Icons.add),
              label: Text(l.competitionNew),
            )
          : null,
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
          return ListView(
            // Bottom padding keeps the last entry clear of the button.
            padding: pagePadding(context, bottom: 96),
            children: [
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionHeader(l.competitionsAll, subtitle: l.competitionsCount(list.length)),
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (var i = 0; i < list.length; i++) ...[
                            if (i > 0) const Divider(),
                            _CompetitionTile(
                              key: ValueKey(list[i].id),
                              competition: list[i],
                              onOpen: () => Navigator.of(context).push(CompetitionPage.route(list[i].id)),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CompetitionTile extends StatelessWidget {
  const _CompetitionTile({super.key, required this.competition, required this.onOpen});

  final Competition competition;
  final VoidCallback onOpen;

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
      trailing: const Icon(Icons.chevron_right),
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

final _networkAddressesProvider = FutureProvider.autoDispose<List<String>>((ref) => networkAddresses());

/// Where the data of this computer can be reached: only here, or the address
/// other devices on the network enter to connect.
class _LocalAccessLabel extends ConsumerWidget {
  const _LocalAccessLabel({required this.local, required this.wide});

  final LocalHosting local;
  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final l = context.l10n;
    final String text;
    final IconData icon;
    if (!local.shareOnNetwork) {
      icon = Icons.computer;
      text = l.localOnlyHere;
    } else {
      icon = Icons.lan_outlined;
      final addresses = ref.watch(_networkAddressesProvider).value ?? const [];
      text = addresses.isEmpty
          ? l.localOthersPort(local.port)
          : l.localOthersAddress(addresses.first, local.port);
    }
    final tooltip = [
      l.localDataFolder(local.dataFolder),
      if (local.shareOnNetwork) ...[
        l.localConnectWith,
        for (final a in ref.watch(_networkAddressesProvider).value ?? const <String>[])
          '  ${l.localAddressPort(a, local.port)}',
      ],
    ].join('\n');
    return Tooltip(
      message: tooltip,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: style?.color),
          if (wide) ...[
            const SizedBox(width: Space.xs + 2),
            SelectableText(text, style: style),
          ],
        ],
      ),
    );
  }
}
