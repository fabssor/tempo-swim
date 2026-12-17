import 'package:material_ui/material_ui.dart';

import '../../domain/dates.dart';
import '../../theme/app_theme.dart';
import '../../l10n/l10n.dart';

/// Values entered in [CompetitionDialog].
class CompetitionInput {
  const CompetitionInput({required this.name, required this.date, required this.location});

  final String name;

  /// ISO date (YYYY-MM-DD) or empty.
  final String date;
  final String location;
}

/// Creates a new competition, or edits one if [initial] is given.
class CompetitionDialog extends StatefulWidget {
  const CompetitionDialog({super.key, this.initial, this.onDelete});

  final CompetitionInput? initial;

  /// Offers to delete the competition; called after the dialog has closed.
  final VoidCallback? onDelete;

  @override
  State<CompetitionDialog> createState() => _CompetitionDialogState();
}

class _CompetitionDialogState extends State<CompetitionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _location = TextEditingController(text: widget.initial?.location);
  late DateTime? _date = DateTime.tryParse(widget.initial?.date ?? '');

  @override
  void dispose() {
    _name.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) setState(() => _date = picked);
  }

  /// Everything required is there: the main button is enabled (§5.12).
  bool get _valid => _name.text.trim().isNotEmpty;

  void _submit() {
    if (!_valid || !_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(CompetitionInput(
      name: _name.text.trim(),
      date: _date == null ? '' : toIsoDate(_date!),
      location: _location.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    final l = context.l10n;
    final cancel = TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.actionCancel));
    final submit = FilledButton(onPressed: _valid ? _submit : null, child: Text(editing ? l.actionSave : l.actionCreate));
    return AlertDialog(
      title: Text(editing ? l.competitionEdit : l.competitionNew),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: l.fieldName,
                  hintText: l.competitionNameHint,
                ),
                textInputAction: TextInputAction.next,
                validator: (v) => (v == null || v.trim().isEmpty) ? l.competitionNameMissing : null,
                onChanged: (_) => setState(() {}),
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: Space.m),
              TextFormField(
                controller: _location,
                decoration: InputDecoration(
                  labelText: l.competitionLocation,
                  prefixIcon: const Icon(Icons.place_outlined),
                ),
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: Space.m),
              // The date opens a picker; the field look keeps it consistent
              // with the text fields above.
              InputDecorator(
                decoration: InputDecoration(
                  labelText: l.competitionDate,
                  helperText: l.competitionDateHelper,
                  prefixIcon: const Icon(Icons.event_outlined),
                  contentPadding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.xs),
                  suffixIcon: _date == null
                      ? null
                      : IconButton(
                          tooltip: l.competitionDateRemove,
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(() => _date = null),
                        ),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: _pickDate,
                    child: Text(_date == null ? l.competitionDatePick : formatIsoDate(l, toIsoDate(_date!))),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (widget.onDelete == null) ...[cancel, submit] else
          // Destructive and rare: apart from the everyday buttons.
          Row(
            children: [
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onDelete!();
                },
                icon: const Icon(Icons.delete_outline),
                label: Text(l.competitionDeleteMenu),
              ),
              const Spacer(),
              cancel,
              const SizedBox(width: Space.s),
              submit,
            ],
          ),
      ],
    );
  }
}
