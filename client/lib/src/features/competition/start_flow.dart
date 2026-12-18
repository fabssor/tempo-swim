import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../widgets/messages.dart';
import 'competition_provider.dart';

/// Starts the competition (locking the setup), or goes back to setup, after
/// a confirmation. The one way to do it, from the Times page and from the
/// lock line of every setup page.
Future<void> setCompetitionStarted(BuildContext context, WidgetRef ref, Int64 competitionId,
    {required bool started, bool resume = false}) async {
  final l = context.l10n;
  final ok = await confirm(
    context,
    title: started ? (resume ? l.resumeTitle : l.startTitle) : l.reopenTitle,
    message: started ? l.startMessage : l.reopenMessage,
    action: started ? (resume ? l.resumeAction : l.startAction) : l.reopenAction,
    icon: started ? Icons.play_arrow_outlined : Icons.undo,
    destructive: false,
  );
  if (!ok || !context.mounted) return;
  try {
    await ref.read(competitionProvider(competitionId).notifier).setStarted(started: started);
  } catch (e) {
    if (context.mounted) showError(context, started ? l.errorStart : l.errorReopen, e);
  }
}

/// The one line every setup page shows while the competition runs
/// (ui-review 6.11): neutral, with the way back to setup.
class SetupLockLine extends ConsumerWidget {
  const SetupLockLine({super.key, required this.competitionId});

  final Int64 competitionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.only(left: Space.m, right: Space.xs),
      decoration: BoxDecoration(color: scheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Icon(Icons.lock_outline, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: Space.s),
          Expanded(child: Text(l.setupLocked, style: theme.textTheme.bodyMedium)),
          TextButton(
            onPressed: () => setCompetitionStarted(context, ref, competitionId, started: false),
            child: Text(l.reopenAction),
          ),
        ],
      ),
    );
  }
}
