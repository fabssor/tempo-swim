import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../connection/local_server.dart';
import '../connection/server_connection.dart';
import '../features/about/about_page.dart';
import '../features/settings/settings_dialog.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import 'connection_status_chip.dart';
import 'wordmark.dart';

/// One entry of the navigation sidebar.
class SidebarEntry {
  const SidebarEntry({
    required this.icon,
    required this.label,
    this.selected = false,
    this.heading,
    this.headingLock,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Set on the first entry of a group: the group's name, shown above it. The
  /// icon-only sidebar draws a line between groups instead.
  final String? heading;

  /// Set when the group is locked: a small lock after [heading], with this
  /// text as its tooltip.
  final String? headingLock;
}

/// The top of the sidebar inside a competition: its name and details.
@immutable
class SidebarHead {
  const SidebarHead({required this.title, this.details = const []});

  final String title;

  /// E.g. the date and the location, one per line.
  final List<String> details;
}

/// The frame of every page that works on data: navigation sidebar on the
/// left, the page on the right (with its own header, see `SectionPage`).
/// Narrow windows get an icon-only sidebar, so that the content keeps its
/// width.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    this.head,
    this.back,
    required this.entries,
    required this.body,
    this.showAbout = true,
  });

  static const sidebarWidth = 248.0;
  static const compactSidebarWidth = 72.0;

  /// Windows narrower than this get the icon-only sidebar.
  static const compactBelow = 1000.0;

  /// The competition at the top of the sidebar; null shows the wordmark.
  final SidebarHead? head;

  /// Entry above [entries] that leads one level up.
  final SidebarEntry? back;
  final List<SidebarEntry> entries;

  final Widget body;

  /// The "About" entry at the bottom of the sidebar (not on the About page).
  final bool showAbout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final compact = MediaQuery.sizeOf(context).width < compactBelow;
    return Material(
      color: theme.scaffoldBackgroundColor,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Sidebar(compact: compact, head: head, back: back, entries: entries, showAbout: showAbout),
          Expanded(child: Scaffold(body: body)),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.compact, this.head, this.back, required this.entries, required this.showAbout});

  final bool compact;
  final SidebarHead? head;
  final SidebarEntry? back;
  final List<SidebarEntry> entries;
  final bool showAbout;

  @override
  Widget build(BuildContext context) {
    final colors = context.sidebarColors;
    return SizedBox(
      width: compact ? AppShell.compactSidebarWidth : AppShell.sidebarWidth,
      child: Material(
        color: colors.background,
        child: Padding(
          padding: compact ? const EdgeInsets.all(Space.s) : const EdgeInsets.symmetric(horizontal: Space.m, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SidebarTop(head: head, compact: compact),
              const SizedBox(height: Space.s),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (back != null) ...[
                        _SidebarButton(entry: back!, compact: compact),
                        Divider(height: Space.m, color: colors.divider),
                      ],
                      for (final (i, entry) in entries.indexed) ...[
                        if (entry.heading case final heading?)
                          if (!compact)
                            _SidebarHeading(heading, first: i == 0, lock: entry.headingLock)
                          // Above the first group there is a line already.
                          else if (i > 0)
                            Padding(
                              padding: const EdgeInsets.only(bottom: Space.xs),
                              child: Divider(color: colors.divider),
                            ),
                        _SidebarButton(entry: entry, compact: compact),
                      ],
                    ],
                  ),
                ),
              ),
              // The wide sidebar has the settings next to the live status,
              // so that every entry fits on a laptop screen.
              if (compact) ...[
                const SizedBox(height: Space.s),
                if (showAbout) _SidebarButton(compact: compact, entry: _aboutEntry(context)),
                _SidebarButton(
                  compact: compact,
                  entry: SidebarEntry(icon: Icons.settings_outlined, label: context.l10n.settingsTitle, onTap: () => _openSettings(context)),
                ),
              ],
              Divider(height: Space.m, color: colors.divider),
              _ConnectionFooter(compact: compact, showAbout: showAbout),
            ],
          ),
        ),
      ),
    );
  }
}

SidebarEntry _aboutEntry(BuildContext context) => SidebarEntry(
      icon: Icons.info_outline,
      label: context.l10n.aboutTitle,
      onTap: () => Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => const AboutPage())),
    );

void _openSettings(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const SettingsDialog());

class _SidebarHeading extends StatelessWidget {
  const _SidebarHeading(this.text, {required this.first, this.lock});

  final String text;
  final bool first;
  final String? lock;

  @override
  Widget build(BuildContext context) {
    final muted = context.sidebarColors.muted;
    return Padding(
      // In line with the icons of the entries.
      padding: EdgeInsets.fromLTRB(Space.m - Space.xs, first ? Space.xs : 12, Space.s, Space.xs + 2),
      child: Row(
        children: [
          Flexible(
            child: Semantics(
              header: true,
              child: Text(text,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(color: muted)),
            ),
          ),
          // Locked: visible from every page, also from Times and Results.
          if (lock != null) ...[
            const SizedBox(width: Space.xs),
            Tooltip(
              message: lock,
              child: Semantics(label: lock, child: Icon(Icons.lock_outline, size: 14, color: muted)),
            ),
          ],
        ],
      ),
    );
  }
}

/// The wordmark, or inside a competition its name, date and location.
class _SidebarTop extends StatelessWidget {
  const _SidebarTop({required this.head, required this.compact});

  final SidebarHead? head;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.sidebarColors;
    final theme = Theme.of(context);
    final head = this.head;
    if (head == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(Space.s, Space.s, Space.s, Space.m),
        child: compact
            ? Center(child: Wordmark(size: 18, color: colors.strong))
            : Wordmark(color: colors.strong),
      );
    }
    if (compact) {
      // No room for the name: it is in the tooltip.
      return Tooltip(
        message: [head.title, ...head.details].join('\n'),
        child: Padding(
          padding: const EdgeInsets.only(top: Space.s),
          child: Icon(Icons.pool, size: 28, color: colors.strong, semanticLabel: head.title),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.s, Space.s, Space.s, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(head.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(color: colors.strong, height: 1.15)),
          ),
          const SizedBox(height: Space.xs),
          for (final line in head.details)
            Text(line,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(color: colors.muted, height: 1.3)),
        ],
      ),
    );
  }
}

class _SidebarButton extends StatelessWidget {
  const _SidebarButton({required this.entry, required this.compact});

  final SidebarEntry entry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.sidebarColors;
    final highlighted = entry.selected;
    final foreground = highlighted ? colors.onSelected : colors.text;
    final button = Semantics(
      button: true,
      selected: entry.selected,
      label: compact ? entry.label : null,
      child: Material(
        color: highlighted ? colors.selected : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: entry.onTap,
          hoverColor: colors.hover,
          focusColor: colors.focus,
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            // The yellow marker of "now": where this window is.
            decoration: highlighted
                ? BoxDecoration(border: Border(left: BorderSide(color: colors.marker, width: 4)))
                : null,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: compact ? 0 : Space.m - Space.xs),
              child: Row(
                mainAxisAlignment: compact ? MainAxisAlignment.center : MainAxisAlignment.start,
                children: [
                  Icon(entry.icon, size: 20, color: foreground),
                  if (!compact) ...[
                    const SizedBox(width: Space.m - Space.xs),
                    Flexible(
                      child: Text(entry.label,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .titleSmall
                              ?.copyWith(color: foreground)),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: compact ? Tooltip(message: entry.label, child: button) : button,
    );
  }
}

/// The addresses of this computer on the network (overridden in tests).
final networkAddressesProvider = FutureProvider.autoDispose<List<String>>((ref) => networkAddresses());

/// Bottom of the sidebar: live status, where the data is, and leaving it.
class _ConnectionFooter extends ConsumerWidget {
  const _ConnectionFooter({required this.compact, required this.showAbout});

  final bool compact;
  final bool showAbout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(connectionProvider.select((c) => c.info));
    final local = ref.watch(connectionProvider.select((c) => c.local));
    final colors = context.sidebarColors;
    final l = context.l10n;

    // Where the data is: on a server, only here, or shared with other devices.
    String? text;
    String? details;
    IconData icon = Icons.dns_outlined;
    if (local == null) {
      if (info != null) text = l.footerServer(info.serverName, info.version);
    } else if (!local.shareOnNetwork) {
      icon = Icons.computer;
      text = l.localOnlyHere;
      details = l.localDataFolder(local.dataFolder);
    }
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.muted);

    // Only this computer uses local data that is not shared: nothing to sync.
    final chip = local == null || local.shareOnNetwork;
    final where = text == null
        ? null
        : Tooltip(
            message: details ?? text,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 18, color: colors.muted),
                if (!compact) ...[
                  const SizedBox(width: Space.s),
                  Flexible(child: SelectableText(text, style: style)),
                ],
              ],
            ),
          );
    final first = chip ? ConnectionStatusChip(compact: compact) : where;
    return Column(
      crossAxisAlignment: compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        if (compact) ...[
          ?first,
          const SizedBox(height: Space.s),
        ] else
          Row(
            children: [
              Expanded(child: Align(alignment: AlignmentDirectional.centerStart, child: first)),
              if (showAbout)
                IconButton(
                  tooltip: l.aboutTitle,
                  color: colors.text,
                  icon: const Icon(Icons.info_outline, size: 20),
                  onPressed: () => _aboutEntry(context).onTap(),
                ),
              IconButton(
                tooltip: l.settingsTitle,
                color: colors.text,
                icon: const Icon(Icons.settings_outlined, size: 20),
                onPressed: () => _openSettings(context),
              ),
            ],
          ),
        if (chip && where != null) ...[
          const SizedBox(height: Space.xs),
          where,
        ],
        const SizedBox(height: Space.xs),
        // The address the others need, large enough to read it out.
        if (local != null && local.shareOnNetwork)
          SizedBox(
            width: compact ? null : double.infinity,
            child: _SidebarButton(
              compact: compact,
              entry: SidebarEntry(
                icon: Icons.lan_outlined,
                label: l.otherDevices,
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => _OtherDevicesDialog(port: local.port, dataFolder: local.dataFolder),
                ),
              ),
            ),
          ),
        SizedBox(
          width: compact ? null : double.infinity,
          child: _SidebarButton(
            compact: compact,
            entry: SidebarEntry(
              icon: Icons.logout,
              label: local != null ? l.sidebarCloseLocal : l.sidebarDisconnect,
              onTap: () => ref.read(connectionProvider.notifier).disconnect(),
            ),
          ),
        ),
      ],
    );
  }
}

/// How other devices connect to the data on this computer: the address in
/// large type, to be read out across the room.
class _OtherDevicesDialog extends ConsumerWidget {
  const _OtherDevicesDialog({required this.port, required this.dataFolder});

  final int port;
  final String dataFolder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final addresses = ref.watch(networkAddressesProvider);
    final label = theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant);
    final big = theme.textTheme.displaySmall?.copyWith(fontFeatures: tabularFigures, color: scheme.onSurface);
    return AlertDialog(
      title: Text(l.otherDevices),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.otherDevicesIntro(l.connectModeRemote)),
            const SizedBox(height: Space.l),
            switch (addresses) {
              AsyncData(value: final list) when list.isEmpty =>
                Text(l.otherDevicesNoAddress, style: TextStyle(color: scheme.error)),
              AsyncData(value: final list) => Table(
                  defaultColumnWidth: const IntrinsicColumnWidth(),
                  defaultVerticalAlignment: TableCellVerticalAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    TableRow(children: [
                      Text(l.connectHost, style: label),
                      Padding(padding: const EdgeInsets.only(left: Space.xl), child: Text(l.connectPort, style: label)),
                    ]),
                    for (final address in list)
                      TableRow(children: [
                        SelectableText(address, style: big),
                        Padding(
                          padding: const EdgeInsets.only(left: Space.xl),
                          child: SelectableText('$port', style: big),
                        ),
                      ]),
                  ],
                ),
              _ => const SizedBox(height: 48, child: Center(child: CircularProgressIndicator())),
            },
            const SizedBox(height: Space.l),
            Text(l.localDataFolder(dataFolder), style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionClose)),
      ],
    );
  }
}
