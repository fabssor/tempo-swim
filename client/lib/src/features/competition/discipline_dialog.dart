import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/disciplines.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../theme/app_theme.dart';
import '../../widgets/messages.dart';
import '../../l10n/l10n.dart';

class DisciplineInput {
  const DisciplineInput({required this.distanceM, required this.stroke, required this.laneCount});

  final int distanceM;
  final Stroke stroke;
  final int laneCount;
}

/// Adds a discipline, or edits [initial].
class DisciplineDialog extends StatefulWidget {
  const DisciplineDialog({
    super.key,
    this.initial,
    this.initialLaneCount = defaultLaneCount,
    this.existing = const [],
    this.registered = 0,
  });

  final Discipline? initial;
  final int initialLaneCount;

  /// Disciplines already in the competition, to catch duplicates early.
  final List<Discipline> existing;

  /// Participants registered for [initial]. While > 0, distance and stroke
  /// are fixed (the server rejects changing them); lanes stay editable.
  final int registered;

  @override
  State<DisciplineDialog> createState() => _DisciplineDialogState();
}

class _DisciplineDialogState extends State<DisciplineDialog> {
  final _formKey = GlobalKey<FormState>();
  late int _distance = widget.initial?.distanceM ?? 50;
  late Stroke _stroke = widget.initial?.stroke ?? Stroke.STROKE_FREESTYLE;
  late final _lanes =
      TextEditingController(text: '${widget.initial?.laneCount ?? widget.initialLaneCount}');

  @override
  void dispose() {
    _lanes.dispose();
    super.dispose();
  }

  bool get _locked => widget.registered > 0;

  bool get _isDuplicate => widget.existing.any((d) =>
      d.id != widget.initial?.id && d.distanceM == _distance && d.stroke == _stroke);

  void _submit() {
    if (!_formKey.currentState!.validate() || _isDuplicate) return;
    Navigator.of(context).pop(
        DisciplineInput(distanceM: _distance, stroke: _stroke, laneCount: int.parse(_lanes.text)));
  }

  @override
  Widget build(BuildContext context) {
    final distances = {...commonDistances, _distance}.toList()..sort();
    final l = context.l10n;
    return AlertDialog(
      title: Text(widget.initial == null ? l.disciplineAdd : l.disciplineEdit),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<int>(
                initialValue: _distance,
                decoration: InputDecoration(labelText: l.disciplineDistance),
                items: [
                  for (final d in distances) DropdownMenuItem(value: d, child: Text(l.disciplineDistanceItem(d))),
                ],
                onChanged: _locked ? null : (v) => setState(() => _distance = v!),
              ),
              const SizedBox(height: Space.m),
              DropdownButtonFormField<Stroke>(
                initialValue: _stroke,
                decoration: InputDecoration(labelText: l.disciplineStroke),
                items: [
                  for (final s in selectableStrokes)
                    DropdownMenuItem(value: s, child: Text(strokeLabel(l, s))),
                ],
                onChanged: _locked ? null : (v) => setState(() => _stroke = v!),
              ),
              const SizedBox(height: Space.m),
              TextFormField(
                controller: _lanes,
                decoration: InputDecoration(
                  labelText: l.disciplineLanes,
                  helperText: l.disciplineLanesHelper(maxLaneCount),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  return (n == null || n < 1 || n > maxLaneCount) ? l.disciplineLanesError(maxLaneCount) : null;
                },
                onFieldSubmitted: (_) => _submit(),
              ),
              if (_locked) ...[
                const SizedBox(height: Space.m),
                InlineMessage(
                  l.disciplineLockedTitle,
                  kind: MessageKind.info,
                  detail: l.disciplineLockedDetail(widget.registered),
                ),
              ],
              if (_isDuplicate) ...[
                const SizedBox(height: Space.m),
                InlineMessage(
                    l.disciplineDuplicate(disciplineName(l, Discipline(distanceM: _distance, stroke: _stroke)))),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionCancel)),
        FilledButton(
          onPressed: _isDuplicate ? null : _submit,
          child: Text(widget.initial == null ? l.actionAdd : l.actionSave),
        ),
      ],
    );
  }
}
