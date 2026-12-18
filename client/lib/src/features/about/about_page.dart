import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../connection/server_connection.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/layout.dart';
import 'about_providers.dart';

/// Versions of the app and the server, where to report bugs and how to
/// contribute. Reached from the sidebar of every page.
class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final client = ref.watch(clientVersionProvider).value;
    final info = ref.watch(connectionProvider.select((c) => c.info));
    final server = info?.version;
    final differs = client != null && server != null && client != server;

    return AppShell(
      back: SidebarEntry(
        icon: Icons.arrow_back,
        label: l.aboutBack,
        onTap: () => Navigator.of(context).pop(),
      ),
      entries: [
        SidebarEntry(
          icon: Icons.info_outline,
          label: l.aboutTitle,
          selected: true,
          onTap: () {},
        ),
      ],
      showAbout: false,
      body: SectionPage(
        title: l.aboutTitle,
        subtitle: l.aboutSubtitle,
        child: ListView(
          padding: pagePadding(context, top: Space.s),
          children: [
            ContentWidth(
              maxWidth: 640,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(Space.l),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              l.aboutVersions,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(height: Space.m),
                          _VersionRow(
                            label: l.aboutClient,
                            version: client ?? '',
                            valueKey: const Key('about-client-version'),
                          ),
                          const Divider(height: Space.l),
                          _VersionRow(
                            label: l.aboutServer,
                            version: server == null
                                ? null
                                : (server.isEmpty
                                      ? l.aboutServerUnknown
                                      : server),
                            missing: l.aboutServerNone,
                            detail: info?.serverName,
                            valueKey: const Key('about-server-version'),
                          ),
                          if (differs) ...[
                            const SizedBox(height: Space.m),
                            Text(
                              l.aboutVersionDiffers,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: context.statusColors.warning,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: Space.xl),
                  _LinkBlock(
                    title: l.aboutBugTitle,
                    text: l.aboutBugText,
                    button: FilledButton.icon(
                      onPressed: () => _open(context, ref, issuesUrl),
                      icon: const Icon(Icons.bug_report_outlined),
                      label: Text(l.aboutBugButton),
                    ),
                  ),
                  const SizedBox(height: Space.xl),
                  _LinkBlock(
                    title: l.aboutContributeTitle,
                    text: l.aboutContributeText,
                    button: OutlinedButton.icon(
                      onPressed: () => _open(context, ref, repositoryUrl),
                      icon: const Icon(Icons.code),
                      label: Text(l.aboutContributeButton),
                    ),
                  ),
                  const SizedBox(height: Space.xl),
                  Text(
                    l.aboutLicense,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.aboutOpenFailed(url);
    var opened = false;
    try {
      opened = await ref.read(linkOpenerProvider).open(url);
    } catch (_) {}
    if (!opened) messenger.showSnackBar(SnackBar(content: Text(message)));
  }
}

/// A version in large tabular figures, like a scoreboard, next to its name.
class _VersionRow extends StatelessWidget {
  const _VersionRow({
    required this.label,
    required this.version,
    this.missing,
    this.detail,
    required this.valueKey,
  });

  final String label;
  final String? version;
  final String? missing;
  final String? detail;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final text = version == null
        ? Text(
            missing ?? '',
            key: valueKey,
            style: theme.textTheme.titleMedium?.copyWith(color: muted),
          )
        : SelectableText(
            version!,
            key: valueKey,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontFeatures: tabularFigures,
            ),
          );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.titleSmall),
              if (detail != null && detail!.isNotEmpty)
                Text(
                  detail!,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
            ],
          ),
        ),
        text,
      ],
    );
  }
}

class _LinkBlock extends StatelessWidget {
  const _LinkBlock({
    required this.title,
    required this.text,
    required this.button,
  });

  final String title;
  final String text;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: theme.textTheme.titleMedium),
        ),
        const SizedBox(height: Space.xs),
        Text(
          text,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Space.m),
        button,
      ],
    );
  }
}
