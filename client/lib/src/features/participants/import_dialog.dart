import 'package:fixnum/fixnum.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/dates.dart';
import '../../domain/participants.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../generated/tempo/v1/participant.pb.dart';
import '../../theme/app_theme.dart';
import '../../widgets/messages.dart';
import '../competitions/competitions_provider.dart';
import 'participants_provider.dart';
import '../../l10n/l10n.dart';

/// Copies participants from another competition. Pops with the result of the
/// import, or null if cancelled.
class ImportDialog extends ConsumerStatefulWidget {
  const ImportDialog({super.key, required this.competitionId});

  final Int64 competitionId;

  @override
  ConsumerState<ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends ConsumerState<ImportDialog> {
  Int64? _sourceId;

  /// Deselected participants of the source; everything else is imported.
  final _excluded = <Int64>{};
  bool _importing = false;

  Future<void> _import(List<Int64> ids) async {
    setState(() => _importing = true);
    try {
      final result = await ref
          .read(rosterProvider(widget.competitionId).notifier)
          .importFrom(_sourceId!, participantIds: ids);
      if (mounted) Navigator.of(context).pop(result);
    } catch (e) {
      if (mounted) {
        setState(() => _importing = false);
        showError(context, context.l10n.errorImportParticipants, e);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final sources = (ref.watch(competitionsProvider).value ?? const <Competition>[])
        .where((c) => c.id != widget.competitionId)
        .toList();
    final source = _sourceId == null ? null : ref.watch(rosterProvider(_sourceId!));
    final candidates = source?.value?.participants ?? const <Participant>[];
    // Those already here cannot be chosen. Watching the roster also keeps it
    // loaded, which the import needs to write to it.
    final present = ref.watch(rosterProvider(widget.competitionId)).value?.participants ?? const <Participant>[];
    final selectable = candidates
        .where((p) => !isDuplicateParticipant(present,
            firstName: p.firstName, lastName: p.lastName, birthYear: p.birthYear))
        .toList();
    final selected = [
      for (final p in selectable)
        if (!_excluded.contains(p.id)) p.id,
    ];
    final allSelected = selected.length == selectable.length;
    final l = context.l10n;

    return AlertDialog(
      title: Text(l.importTitle),
      content: SizedBox(
        width: 560,
        height: 520,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.importInfo,
              style: muted,
            ),
            const SizedBox(height: Space.m),
            DropdownButtonFormField<Int64>(
              initialValue: _sourceId,
              decoration: InputDecoration(labelText: l.importFrom),
              isExpanded: true,
              items: [
                for (final c in sources)
                  DropdownMenuItem(
                    value: c.id,
                    child: Text.rich(
                      TextSpan(text: c.name, children: [
                        if (c.date.isNotEmpty)
                          TextSpan(
                            text: '\u2002${formatIsoDate(l, c.date)}',
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                          ),
                      ]),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: _importing
                  ? null
                  : (id) => setState(() {
                      _sourceId = id;
                      _excluded.clear();
                    }),
            ),
            const SizedBox(height: Space.m),
            Expanded(child: _list(source, candidates, selectable, allSelected, muted)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _importing ? null : () => Navigator.of(context).pop(), child: Text(l.actionCancel)),
        FilledButton(
          onPressed: _importing || selected.isEmpty ? null : () => _import(selected),
          child: BusyLabel(
            busy: _importing,
            label: l.importAction(selected.length),
          ),
        ),
      ],
    );
  }

  Widget _list(
    AsyncValue<Roster>? source,
    List<Participant> candidates,
    List<Participant> selectable,
    bool allSelected,
    TextStyle? muted,
  ) {
    final l = context.l10n;
    if (source == null) {
      return Center(child: Text(l.importChooseSource, style: muted));
    }
    if (source.error case final error?) return InlineMessage(l.errorLoadParticipants, detail: '$error');
    if (source.value == null) return Center(child: CircularProgressIndicator(semanticsLabel: l.loading));
    if (candidates.isEmpty) return Center(child: Text(l.importSourceEmpty, style: muted));

    final clubs = source.value!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          tristate: true,
          value: allSelected ? true : (_excluded.length == selectable.length ? false : null),
          title: Text(l.importSelectAll(selectable.length)),
          subtitle: selectable.length < candidates.length
              ? Text(l.importAlreadyCount(candidates.length - selectable.length), style: muted)
              : null,
          onChanged: _importing || selectable.isEmpty
              ? null
              : (_) => setState(() {
                  if (allSelected) {
                    _excluded.addAll(selectable.map((p) => p.id));
                  } else {
                    _excluded.clear();
                  }
                }),
        ),
        const Divider(),
        Expanded(
          child: ListView.builder(
            itemCount: candidates.length,
            itemBuilder: (context, i) {
              final p = candidates[i];
              final exists = !selectable.contains(p);
              final club = clubs.club(p.clubId)?.name;
              return CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                value: !exists && !_excluded.contains(p.id),
                title: Text(participantName(p)),
                subtitle: Text.rich(
                  TextSpan(
                    text: ['${p.birthYear}', genderLabel(l, p.gender), ?club].join(', '),
                    children: [
                      if (exists)
                        TextSpan(
                          text: '\u2002${l.importAlready}',
                          style: TextStyle(color: Theme.of(context).colorScheme.primary),
                        ),
                    ],
                  ),
                  style: muted?.copyWith(fontFeatures: tabularFigures),
                ),
                onChanged: _importing || exists
                    ? null
                    : (v) => setState(() => v! ? _excluded.remove(p.id) : _excluded.add(p.id)),
              );
            },
          ),
        ),
      ],
    );
  }
}
