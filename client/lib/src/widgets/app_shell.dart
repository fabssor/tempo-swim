import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../connection/local_server.dart';
import '../connection/server_connection.dart';
import '../features/settings/settings_dialog.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import 'connection_status_chip.dart';

/// One entry of the navigation sidebar.
class SidebarEntry {
  const SidebarEntry({required this.icon, required this.label, this.selected = false, this.heading, required this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Set on the first entry of a group: the group's name, shown above it. The
  /// icon-only sidebar draws a line between groups instead.
  final String? heading;
}

/// The frame of every page that works on data: navigation sidebar on the
/// left, top bar and content on the right. Narrow windows get an icon-only
/// sidebar, so that the content keeps its width.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    this.title,
    this.subtitle,
    this.back,
    required this.entries,
    required this.body,
  });

  static const sidebarWidth = 248.0;
  static const compactSidebarWidth = 72.0;

  /// Windows narrower than this get the icon-only sidebar.
  static const compactBelow = 1000.0;

  /// Null: no top bar (the page's own header says it all).
  final String? title;
  final String? subtitle;

  /// Entry above [entries] that leads one level up.
  final SidebarEntry? back;
  final List<SidebarEntry> entries;

  final Widget body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final compact = MediaQuery.sizeOf(context).width < compactBelow;
    return Material(
      color: theme.scaffoldBackgroundColor,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Sidebar(compact: compact, back: back, entries: entries),
          Expanded(
            child: Scaffold(
              appBar: title == null
                  ? null
                  : AppBar(
                      automaticallyImplyLeading: false,
                      toolbarHeight: 72,
                      titleSpacing: Space.l,
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(title!,
                                overflow: TextOverflow.ellipsis, style: theme.textTheme.headlineSmall),
                          ),
                          if (subtitle != null)
                            Text(subtitle!,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium
                                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
              body: body,
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.compact, this.back, required this.entries});

  final bool compact;
  final SidebarEntry? back;
  final List<SidebarEntry> entries;

  @override
  Widget build(BuildContext context) {
    final colors = context.sidebarColors;
    final title = Theme.of(context).textTheme.headlineSmall?.copyWith(color: colors.strong);
    return SizedBox(
      width: compact ? AppShell.compactSidebarWidth : AppShell.sidebarWidth,
      child: Material(
        color: colors.background,
        child: Padding(
          padding: EdgeInsets.all(compact ? Space.s : Space.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.s, vertical: Space.s),
                child: Row(
                  mainAxisAlignment: compact ? MainAxisAlignment.center : MainAxisAlignment.start,
                  children: [
                    ExcludeSemantics(child: Icon(Icons.pool, size: 28, color: colors.strong)),
                    if (!compact) ...[
                      const SizedBox(width: Space.s + Space.xs),
                      Text(context.l10n.appTitle, style: title),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: Space.l),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (back != null) ...[
                        _SidebarButton(entry: back!, compact: compact),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: Space.s),
                          child: Divider(color: colors.divider),
                        ),
                      ],
                      for (final (i, entry) in entries.indexed) ...[
                        if (entry.heading case final heading?)
                          if (!compact)
                            _SidebarHeading(heading, first: i == 0)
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
              const SizedBox(height: Space.s),
              _SidebarButton(
                compact: compact,
                entry: SidebarEntry(
                  icon: Icons.settings_outlined,
                  label: context.l10n.settingsTitle,
                  onTap: () => showDialog<void>(
                      context: context, builder: (_) => const SettingsDialog()),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.s),
                child: Divider(color: colors.divider),
              ),
              _ConnectionFooter(compact: compact),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarHeading extends StatelessWidget {
  const _SidebarHeading(this.text, {required this.first});

  final String text;
  final bool first;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // In line with the icons of the entries.
      padding: EdgeInsets.fromLTRB(Space.m - Space.xs, first ? 0 : Space.m, Space.s, Space.s),
      child: Semantics(
        header: true,
        child: Text(text,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: context.sidebarColors.muted)),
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
            constraints: const BoxConstraints(minHeight: 44),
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
      padding: const EdgeInsets.only(bottom: Space.xs),
      child: compact ? Tooltip(message: entry.label, child: button) : button,
    );
  }
}

final _networkAddressesProvider = FutureProvider.autoDispose<List<String>>((ref) => networkAddresses());

/// Bottom of the sidebar: live status, where the data is, and leaving it.
class _ConnectionFooter extends ConsumerWidget {
  const _ConnectionFooter({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(connectionProvider.select((c) => c.info));
    final local = ref.watch(connectionProvider.select((c) => c.local));
    final colors = context.sidebarColors;
    final l = context.l10n;

    // Where the data can be reached: only here, or the address other devices
    // on the network enter to connect.
    String? text;
    String? details;
    IconData icon = Icons.dns_outlined;
    if (local == null) {
      if (info != null) text = '${info.serverName} · v${info.version}';
    } else if (!local.shareOnNetwork) {
      icon = Icons.computer;
      text = l.localOnlyHere;
      details = l.localDataFolder(local.dataFolder);
    } else {
      icon = Icons.lan_outlined;
      final addresses = ref.watch(_networkAddressesProvider).value ?? const <String>[];
      text = addresses.isEmpty
          ? l.localOthersPort(local.port)
          : l.localOthersAddress(addresses.first, local.port);
      details = [
        l.localDataFolder(local.dataFolder),
        l.localConnectWith,
        for (final a in addresses) '  ${l.localAddressPort(a, local.port)}',
      ].join('\n');
    }
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.muted);

    return Column(
      crossAxisAlignment: compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        // Only this computer uses local data that is not shared: nothing to sync.
        if (local == null || local.shareOnNetwork) ...[
          ConnectionStatusChip(compact: compact),
          const SizedBox(height: Space.s),
        ],
        if (text != null) ...[
          Tooltip(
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
          ),
          const SizedBox(height: Space.s),
        ],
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
