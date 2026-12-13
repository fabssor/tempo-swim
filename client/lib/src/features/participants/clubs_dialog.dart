import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/participants.dart';
import '../../generated/tempo/v1/participant.pb.dart';
import '../../theme/app_theme.dart';
import '../../widgets/messages.dart';
import 'participants_provider.dart';
import '../../l10n/l10n.dart';

/// Lists the clubs of a competition: add, rename, delete unused ones.
class ClubsDialog extends ConsumerStatefulWidget {
  const ClubsDialog({super.key, required this.competitionId});

  final Int64 competitionId;

  @override
  ConsumerState<ClubsDialog> createState() => _ClubsDialogState();
}

class _ClubsDialogState extends ConsumerState<ClubsDialog> {
  final _name = TextEditingController();
  bool _busy = false;

  RosterNotifier get _notifier => ref.read(rosterProvider(widget.competitionId).notifier);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _run(String action, Future<void> Function() change) async {
    setState(() => _busy = true);
    try {
      await change();
    } catch (e) {
      if (mounted) showError(context, action, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _add(List<Club> clubs) async {
    final name = _name.text.trim();
    final l = context.l10n;
    if (validateName(l, name, what: l.clubName) != null || isDuplicateClub(clubs, name)) return;
    await _run(l.errorAddClub, () async {
      await _notifier.addClub(name);
      _name.clear();
    });
  }

  Future<void> _rename(Club club, List<Club> clubs) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(club: club, clubs: clubs),
    );
    if (name == null || name == club.name || !mounted) return;
    await _run(context.l10n.errorRenameClub, () => _notifier.renameClub(club.id, name));
  }

  Future<void> _delete(Club club) async {
    final l = context.l10n;
    final ok = await confirm(
      context,
      title: l.clubDeleteTitle,
      message: l.clubDeleteMessage(club.name),
      action: l.clubDeleteAction,
    );
    if (ok) await _run(l.errorDeleteClub, () => _notifier.deleteClub(club.id));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final roster = ref.watch(rosterProvider(widget.competitionId)).value;
    final clubs = roster?.clubs ?? const <Club>[];
    final newName = _name.text.trim();
    final duplicate = newName.isNotEmpty && isDuplicateClub(clubs, newName);
    final l = context.l10n;

    return AlertDialog(
      title: Text(l.clubsTitle),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.clubsInfo,
              style: muted,
            ),
            const SizedBox(height: Space.m),
            Flexible(
              child: clubs.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: Space.m),
                      child: Text(l.clubsEmpty, style: muted),
                    )
                  : ListView(
                      shrinkWrap: true,
                      children: [
                        for (final club in clubs)
                          _clubTile(club, clubs, roster!.participants.where((p) => p.clubId == club.id).length, muted),
                      ],
                    ),
            ),
            const Divider(),
            const SizedBox(height: Space.s),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _name,
                    enabled: !_busy,
                    decoration: InputDecoration(
                      labelText: l.clubNew,
                      errorText: duplicate ? l.clubDuplicate : null,
                    ),
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _add(clubs),
                  ),
                ),
                const SizedBox(width: Space.s),
                Padding(
                  padding: const EdgeInsets.only(top: Space.xs),
                  child: FilledButton.tonalIcon(
                    onPressed: _busy || newName.isEmpty || duplicate ? null : () => _add(clubs),
                    icon: const Icon(Icons.add),
                    label: Text(l.actionAdd),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionClose))],
    );
  }

  Widget _clubTile(Club club, List<Club> clubs, int members, TextStyle? muted) {
    final l = context.l10n;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(club.name),
      subtitle: Text(l.swimmerCount(members), style: muted),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l.renameItem(club.name),
            icon: const Icon(Icons.edit_outlined),
            onPressed: _busy ? null : () => _rename(club, clubs),
          ),
          IconButton(
            tooltip: members == 0 ? l.deleteItem(club.name) : l.clubDeleteLocked,
            icon: const Icon(Icons.delete_outline),
            onPressed: _busy || members > 0 ? null : () => _delete(club),
          ),
        ],
      ),
    );
  }
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.club, required this.clubs});

  final Club club;
  final List<Club> clubs;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _name = TextEditingController(text: widget.club.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? get _error {
    final name = _name.text.trim();
    final l = context.l10n;
    return validateName(l, name, what: l.clubName) ??
        (isDuplicateClub(widget.clubs, name, exceptId: widget.club.id) ? l.clubDuplicate : null);
  }

  void _submit() {
    if (_error == null) Navigator.of(context).pop(_name.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.clubRename),
      content: SizedBox(
        width: 400,
        child: TextField(
          controller: _name,
          autofocus: true,
          decoration: InputDecoration(labelText: l.fieldName, errorText: _name.text.isEmpty ? null : error),
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionCancel)),
        FilledButton(onPressed: error == null ? _submit : null, child: Text(l.actionRename)),
      ],
    );
  }
}
