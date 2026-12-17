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
  });

  final Discipline? initial;
  final int initialLaneCount;

  /// Disciplines already in the competition, to catch duplicates early.
  final List<Discipline> existing;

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

  bool get _isDuplicate => widget.existing.any((d) =>
      d.id != widget.initial?.id && d.distanceM == _distance && d.stroke == _stroke);

  bool get _lanesValid {
    final n = int.tryParse(_lanes.text);
    return n != null && n >= 1 && n <= maxLaneCount;
  }

  /// Everything is valid: the main button is enabled (§5.12).
  bool get _valid => _lanesValid && !_isDuplicate;

  void _submit() {
    if (!_valid || !_formKey.currentState!.validate()) return;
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
          autovalidateMode: AutovalidateMode.onUserInteraction,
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
                onChanged: (v) => setState(() => _distance = v!),
              ),
              const SizedBox(height: Space.m),
              DropdownButtonFormField<Stroke>(
                initialValue: _stroke,
                decoration: InputDecoration(labelText: l.disciplineStroke),
                items: [
                  for (final s in selectableStrokes)
                    DropdownMenuItem(value: s, child: Text(strokeLabel(l, s))),
                ],
                onChanged: (v) => setState(() => _stroke = v!),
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
                validator: (_) => _lanesValid ? null : l.disciplineLanesError(maxLaneCount),
                onChanged: (_) => setState(() {}),
                onFieldSubmitted: (_) => _submit(),
              ),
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
          onPressed: _valid ? _submit : null,
          child: Text(widget.initial == null ? l.actionAdd : l.actionSave),
        ),
      ],
    );
  }
}
