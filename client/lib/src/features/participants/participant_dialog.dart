import 'package:fixnum/fixnum.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/age_groups.dart';
import '../../domain/disciplines.dart';
import '../../domain/participants.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../generated/tempo/v1/participant.pb.dart';
import '../../theme/app_theme.dart';
import '../../widgets/messages.dart';
import '../../l10n/l10n.dart';

/// What the dialog collects. [clubName] is empty for "no club"; a name that
/// matches no existing club means "create it".
class ParticipantInput {
  const ParticipantInput({
    required this.firstName,
    required this.lastName,
    required this.birthYear,
    required this.gender,
    required this.clubName,
    required this.disciplineIds,
  });

  final String firstName;
  final String lastName;
  final int birthYear;
  final Gender gender;
  final String clubName;
  final List<Int64> disciplineIds;
}

/// Adds a participant, or edits [initial]. Saving happens through [onSave]
/// while the dialog stays open, so "Save and add another" can clear the form
/// for the next swimmer. [onSave] shows its own errors and returns false on
/// failure.
class ParticipantDialog extends StatefulWidget {
  const ParticipantDialog({
    super.key,
    this.initial,
    required this.competition,
    required this.disciplines,
    required this.clubs,
    required this.participants,
    required this.onSave,
    this.onDelete,
  });

  final Participant? initial;
  final Competition competition;
  final List<Discipline> disciplines;
  final List<Club> clubs;

  /// Everyone already in the competition, to catch duplicates early.
  final List<Participant> participants;

  final Future<bool> Function(ParticipantInput input) onSave;

  /// Offers to delete the swimmer; called after the dialog has closed.
  final VoidCallback? onDelete;

  @override
  State<ParticipantDialog> createState() => _ParticipantDialogState();
}

class _ParticipantDialogState extends State<ParticipantDialog> {
  final _formKey = GlobalKey<FormState>();
  final _firstFocus = FocusNode();
  final _clubFocus = FocusNode();
  late final _first = TextEditingController(text: widget.initial?.firstName);
  late final _last = TextEditingController(text: widget.initial?.lastName);
  late final _birthYear = TextEditingController(text: widget.initial == null ? '' : '${widget.initial!.birthYear}');
  late final _club = TextEditingController(
    text: widget.clubs.where((c) => c.id == widget.initial?.clubId).firstOrNull?.name ?? '',
  );
  late Gender? _gender = widget.initial?.gender;
  late final Set<Int64> _disciplines = {...?widget.initial?.disciplineIds};
  bool _saving = false;

  /// Saved and closing: the live roster already contains the swimmer just
  /// saved, which must not show up as a duplicate of itself.
  bool _closing = false;

  /// Names of swimmers added while the dialog was open ("Save and add another").
  final _added = <String>[];

  bool get _isNew => widget.initial == null;

  @override
  void dispose() {
    for (final c in [_first, _last, _birthYear, _club]) {
      c.dispose();
    }
    _firstFocus.dispose();
    _clubFocus.dispose();
    super.dispose();
  }

  int? get _year => int.tryParse(_birthYear.text);

  bool get _isDuplicate {
    final year = _year;
    if (year == null || _saving || _closing) return false;
    return isDuplicateParticipant(
      widget.participants,
      firstName: _first.text,
      lastName: _last.text,
      birthYear: year,
      exceptId: widget.initial?.id,
    );
  }

  String get _clubName => _club.text.trim();

  bool get _isNewClub => _clubName.isNotEmpty && !isDuplicateClub(widget.clubs, _clubName);

  /// Everything required is there and valid: the main buttons are enabled
  /// (§5.12). Enter in a field still shows what is missing.
  bool get _valid {
    final l = context.l10n;
    final year = _year;
    return validateName(l, _first.text, what: l.fieldFirstName) == null &&
        validateName(l, _last.text, what: l.fieldLastName) == null &&
        year != null &&
        validateBirthYear(l, year) == null &&
        _gender != null &&
        (_clubName.isEmpty || validateName(l, _clubName, what: l.clubName) == null) &&
        !_isDuplicate;
  }

  Future<void> _submit({bool addAnother = false}) async {
    final formOk = _formKey.currentState!.validate();
    if (!formOk || _gender == null || _isDuplicate || _saving) return;

    setState(() => _saving = true);
    final input = ParticipantInput(
      firstName: _first.text.trim(),
      lastName: _last.text.trim(),
      birthYear: _year!,
      gender: _gender!,
      clubName: _clubName,
      // In running order, like the server returns them.
      disciplineIds: [
        for (final d in widget.disciplines)
          if (_disciplines.contains(d.id)) d.id,
      ],
    );
    final ok = await widget.onSave(input);
    if (!mounted) return;
    if (ok && !addAnother) {
      setState(() => _closing = true);
      Navigator.of(context).pop();
      return;
    }
    setState(() => _saving = false);
    if (!ok) return;
    // Next swimmer: club and disciplines often stay the same, the rest not.
    setState(() {
      _added.add('${input.firstName} ${input.lastName}');
      _first.clear();
      _last.clear();
      _birthYear.clear();
      _gender = null;
    });
    _firstFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final year = _year;
    final refYear = referenceYear(widget.competition);
    final l = context.l10n;

    final cancel = TextButton(
      onPressed: _saving ? null : () => Navigator.of(context).pop(),
      child: Text(_added.isEmpty ? l.actionCancel : l.actionDone),
    );
    final submit = FilledButton(
      onPressed: _saving || !_valid ? null : _submit,
      child: BusyLabel(busy: _saving, label: _isNew ? l.actionAdd : l.actionSave),
    );
    return AlertDialog(
      title: Text(_isNew ? l.participantAdd : l.participantEdit),
      scrollable: true,
      content: SizedBox(
        width: 520,
        child: Form(
          key: _formKey,
          // The buttons wait for a valid form, so say what is wrong while typing.
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_added.isNotEmpty) ...[
                InlineMessage(
                  l.participantAdded(_added.last),
                  kind: MessageKind.info,
                  detail: _added.length > 1 ? l.participantAddedCount(_added.length) : null,
                ),
                const SizedBox(height: Space.m),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _first,
                      focusNode: _firstFocus,
                      autofocus: true,
                      enabled: !_saving,
                      decoration: InputDecoration(labelText: l.fieldFirstName),
                      textCapitalization: TextCapitalization.words,
                      validator: (v) => validateName(l, v ?? '', what: l.fieldFirstName),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: Space.m),
                  Expanded(
                    child: TextFormField(
                      controller: _last,
                      enabled: !_saving,
                      decoration: InputDecoration(labelText: l.fieldLastName),
                      textCapitalization: TextCapitalization.words,
                      validator: (v) => validateName(l, v ?? '', what: l.fieldLastName),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.m),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 140,
                    child: TextFormField(
                      controller: _birthYear,
                      enabled: !_saving,
                      decoration: InputDecoration(labelText: l.fieldBirthYear, hintText: l.birthYearHint),
                      style: const TextStyle(fontFeatures: tabularFigures),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                      validator: (v) => validateBirthYear(l, int.tryParse(v ?? '')),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: Space.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          label: l.fieldGender,
                          child: SegmentedButton<Gender>(
                            segments: [
                              for (final g in selectableGenders) ButtonSegment(value: g, label: Text(genderLabel(l, g))),
                            ],
                            selected: {?_gender},
                            emptySelectionAllowed: true,
                            showSelectedIcon: false,
                            // As tall as the birth year field beside it: the
                            // height follows from the padding (20 + 2 × 14).
                            style: SegmentedButton.styleFrom(
                              visualDensity: VisualDensity.standard,
                              padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onSelectionChanged: _saving
                                ? null
                                : (s) => setState(() => _gender = s.firstOrNull),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.m),
              _clubField(),
              const SizedBox(height: Space.m),
              _categoryInfo(year, refYear),
              if (_isDuplicate) ...[
                const SizedBox(height: Space.m),
                InlineMessage(l.participantDuplicate('${_first.text.trim()} ${_last.text.trim()}', year!)),
              ],
              const SizedBox(height: Space.l),
              Text(l.tabDisciplines, style: theme.textTheme.titleSmall),
              const SizedBox(height: Space.s),
              if (widget.disciplines.isEmpty)
                Text(
                  l.participantNoDisciplines,
                  style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                )
              else
                Wrap(
                  spacing: Space.s,
                  runSpacing: Space.s,
                  children: [
                    for (final d in widget.disciplines)
                      FilterChip(
                        label: Text(disciplineName(l, d)),
                        selected: _disciplines.contains(d.id),
                        onSelected: _saving
                            ? null
                            : (v) => setState(() => v ? _disciplines.add(d.id) : _disciplines.remove(d.id)),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
      actions: [
        if (widget.onDelete case final onDelete?)
          // Destructive and rare: apart from the everyday buttons.
          Row(
            children: [
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                onPressed: _saving
                    ? null
                    : () {
                        Navigator.of(context).pop();
                        onDelete();
                      },
                icon: const Icon(Icons.delete_outline),
                label: Text(l.participantDeleteMenu),
              ),
              const Spacer(),
              cancel,
              const SizedBox(width: Space.s),
              submit,
            ],
          )
        else ...[
          cancel,
          if (_isNew)
            OutlinedButton(
              onPressed: _saving || !_valid ? null : () => _submit(addAnother: true),
              child: Text(l.participantSaveAndAdd),
            ),
          submit,
        ],
      ],
    );
  }

  /// Free text with suggestions from the existing clubs. An unknown name
  /// creates a new club on save.
  Widget _clubField() {
    final l = context.l10n;
    return RawAutocomplete<Club>(
      textEditingController: _club,
      focusNode: _clubFocus,
      displayStringForOption: (c) => c.name,
      optionsBuilder: (value) {
        final query = value.text.trim().toLowerCase();
        return widget.clubs.where((c) => c.name.toLowerCase().contains(query));
      },
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) => TextFormField(
        controller: controller,
        focusNode: focusNode,
        enabled: !_saving,
        decoration: InputDecoration(
          labelText: l.fieldClubOptional,
          helperText: _isNewClub ? l.clubWillBeCreated(_clubName) : null,
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: l.noClub,
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(controller.clear),
                ),
        ),
        textCapitalization: TextCapitalization.words,
        validator: (v) => (v ?? '').trim().isEmpty ? null : validateName(l, v!, what: l.clubName),
        onChanged: (_) => setState(() {}),
      ),
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240, maxWidth: 520),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: [
                for (final club in options)
                  ListTile(
                    dense: true,
                    title: Text(club.name),
                    onTap: () {
                      onSelected(club);
                      setState(() {});
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The category as a plain line under the fields; a swimmer in no age
  /// group is a warning.
  Widget _categoryInfo(int? year, int refYear) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    if (year == null || validateBirthYear(l, year) != null || _gender == null) {
      return Text(l.categoryHint, style: muted);
    }
    final age = refYear - year;
    final category = categoryOf(widget.competition, Participant(birthYear: year, gender: _gender));
    if (category == null) {
      return InlineMessage(
        l.categoryNoAgeGroup(age),
        kind: MessageKind.warning,
        detail: l.categoryNoAgeGroupDetail,
      );
    }
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: l.categoryInfo(category.label(l)), style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500)),
        TextSpan(text: '\u2002${l.categoryAge(age, refYear)}', style: muted),
      ]),
    );
  }
}
