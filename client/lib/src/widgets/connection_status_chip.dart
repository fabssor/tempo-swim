import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../connection/server_connection.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';

/// Shows whether live updates are flowing: a distinct icon and text per
/// state, color only as an extra cue.
class ConnectionStatusChip extends ConsumerStatefulWidget {
  const ConnectionStatusChip({super.key, this.compact = false});

  /// Icon only, with the state as tooltip.
  final bool compact;

  @override
  ConsumerState<ConnectionStatusChip> createState() => _ConnectionStatusChipState();
}

class _ConnectionStatusChipState extends ConsumerState<ConnectionStatusChip> {
  ConnectionStatus? _last;

  @override
  Widget build(BuildContext context) {
    // Without a connection the page around the chip is closing (the data was
    // closed or the server left): keep the last state for the moment it takes
    // instead of flashing "Offline". "Offline" is for a lost event stream.
    final current = ref.watch(connectionProvider.select((c) => c.isConnected ? c.status : null));
    final status = current ?? _last ?? ConnectionStatus.disconnected;
    _last = status;
    final compact = widget.compact;
    final scheme = Theme.of(context).colorScheme;
    final colors = context.statusColors;
    final l = context.l10n;
    final (label, icon, background, foreground) = switch (status) {
      ConnectionStatus.connected =>
        (l.connectionLive, Icons.sensors, colors.successContainer, colors.onSuccessContainer),
      ConnectionStatus.connecting =>
        (l.connectionConnecting, Icons.sync, colors.warningContainer, colors.onWarningContainer),
      ConnectionStatus.reconnecting =>
        (l.connectionReconnecting, Icons.sync_problem, colors.warningContainer, colors.onWarningContainer),
      ConnectionStatus.disconnected =>
        (l.connectionOffline, Icons.cloud_off, scheme.errorContainer, scheme.onErrorContainer),
    };
    final chip = Semantics(
      label: l.connectionSemantics(label),
      liveRegion: true,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.m - Space.xs, vertical: Space.xs + 2),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: foreground),
            if (!compact) ...[
              const SizedBox(width: Space.s - 2),
              Flexible(
                child: Text(label,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(color: foreground)),
              ),
            ],
          ],
        ),
      ),
    );
    return compact ? Tooltip(message: label, excludeFromSemantics: true, child: chip) : chip;
  }
}
