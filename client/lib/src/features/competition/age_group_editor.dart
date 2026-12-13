import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/age_groups.dart';
import '../../domain/participants.dart';
import '../../generated/tempo/v1/competition.pb.dart';
import '../../generated/tempo/v1/participant.pb.dart';
import '../../theme/app_theme.dart';
import '../../widgets/layout.dart';
import '../../widgets/messages.dart';
import '../../l10n/l10n.dart';

/// Edits a draft list of age groups: generate them automatically, then
/// adjust single groups. Nothing is sent before "Save".
class AgeGroupEditor extends StatefulWidget {
  const AgeGroupEditor({
    super.key,
    required this.initial,
    required this.referenceYear,
    required this.onSave,
    required this.onCancel,
    this.participants = const [],
  });

  final List<AgeGroup> initial;
  final int referenceYear;
  final Future<void> Function(List<AgeGroup> groups) onSave;
  final VoidCallback onCancel;

  /// Swimmers of the competition: each group shows how many it gets, and
  /// the generator starts from their real age range.
  final List<Participant> participants;

  @override
  State<AgeGroupEditor> createState() => _AgeGroupEditorState();
}

/// One editable row; an empty field means "open".
class _Row {
  _Row(AgeGroup g)
      : min = TextEditingController(text: g.hasMinAge() ? '${g.minAge}' : ''),
        max = TextEditingController(text: g.hasMaxAge() ? '${g.maxAge}' : '');

  final TextEditingController min;
  final TextEditingController max;

  AgeGroup toAgeGroup() => AgeGroup(
        minAge: int.tryParse(min.text),
        maxAge: int.tryParse(max.text),
      );

  void dispose() {
    min.dispose();
    max.dispose();
  }
}

class _AgeGroupEditorState extends State<AgeGroupEditor> {
  late final _range = ageRange(widget.participants, widget.referenceYear);
  late final _from = TextEditingController(text: '${(_range?.min ?? 8).clamp(1, 150)}');
  late final _to = TextEditingController(text: '${(_range?.max ?? 17).clamp((_range?.min ?? 8).clamp(1, 150), 150)}');
  final _width = TextEditingController(text: '2');
  bool _openBelow = true;
  bool _openAbove = true;
  /// Generator settings that could not be used; shown as an error.
  AgeGroupGeneratorSettings? _invalidSettings;
  bool _saving = false;

  late List<_Row> _rows = [for (final g in widget.initial) _Row(g)];

  @override
  void initState() {
    super.initState();
    // A competition without groups starts with a generated proposal.
    if (_rows.isEmpty) _rows = _generatedRows() ?? [];
  }

  @override
  void dispose() {
    for (final c in [_from, _to, _width]) {
      c.dispose();
    }
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  /// Rows from the generator settings, or null if they are invalid (they are
  /// kept in [_invalidSettings] to show the reason).
  List<_Row>? _generatedRows() {
    final settings = AgeGroupGeneratorSettings(
      fromAge: int.tryParse(_from.text) ?? -1,
      toAge: int.tryParse(_to.text) ?? -1,
      bandWidth: int.tryParse(_width.text) ?? 0,
      openBelow: _openBelow,
      openAbove: _openAbove,
    );
    _invalidSettings = settings.isValid ? null : settings;
    if (_invalidSettings != null) return null;
    return [for (final g in generateAgeGroups(settings)) _Row(g)];
  }

  void _generate() {
    setState(() {
      final rows = _generatedRows();
      if (rows == null) return;
      for (final r in _rows) {
        r.dispose();
      }
      _rows = rows;
    });
  }

  void _addRow() {
    final last = _rows.lastOrNull?.toAgeGroup();
    final start = (last != null && last.hasMaxAge()) ? last.maxAge + 1 : null;
    setState(() => _rows.add(_Row(AgeGroup(minAge: start, maxAge: start == null ? null : start + 1))));
  }

  void _removeRow(int index) => setState(() => _rows.removeAt(index).dispose());

  List<AgeGroup> get _groups => [for (final r in _rows) r.toAgeGroup()];

  Future<void> _save() async {
    setState(() => _saving = true);
    await widget.onSave(_groups);
    if (mounted) setState(() => _saving = false);
  }

  /// Index of the first row that makes the list invalid, or null.
  static int? _invalidRow(AppLocalizations l, List<AgeGroup> groups) {
    for (var i = 0; i < groups.length; i++) {
      if (validateAgeGroups(l, groups.sublist(0, i + 1)) != null) return i;
    }
    return null;
  }

  Widget _numberField(TextEditingController c, String label,
      {double width = 96, String? hint, bool invalid = false}) {
    final error = Theme.of(context).colorScheme.error;
    return SizedBox(
      width: width,
      child: TextField(
        controller: c,
        enabled: !_saving,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          isDense: true,
          // Keeps the "open" hint visible in empty fields.
          floatingLabelBehavior: hint == null ? null : FloatingLabelBehavior.always,
          enabledBorder: invalid
              ? OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: error))
              : null,
        ),
        style: const TextStyle(fontFeatures: tabularFigures),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
        onChanged: (_) => setState(() {}),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);
    final groups = _groups;
    final l = context.l10n;
    final error = validateAgeGroups(l, groups);
    final invalidRow = error == null ? null : _invalidRow(l, groups);
    final gaps = ageGroupGaps(l, groups);
    final generatorError = _invalidSettings?.validate(l);
    final counts = widget.participants.isEmpty || error != null
        ? null
        : countByAgeGroup(groups, widget.participants, widget.referenceYear);

    return Column(
      children: [
        Expanded(
          child: SectionPage(
            title: l.ageGroupsTitle,
            subtitle: l.ageGroupsSubtitle,
            child: ListView(
              padding: pagePadding(context, top: Space.s),
              children: [
                ContentWidth(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // --- Generator ---
                      SectionHeader(l.ageGroupsGenerate,
                          subtitle: [
                            l.ageGroupsGenerateSubtitle,
                            if (_range != null) l.ageGroupsSwimmerAges(_range.min, _range.max),
                          ].join(' ')),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(Space.m),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: Space.m,
                                runSpacing: Space.m,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  _numberField(_from, l.ageGroupsFromAge),
                                  _numberField(_to, l.ageGroupsToAge),
                                  _numberField(_width, l.ageGroupsYearsPerGroup, width: 136),
                                ],
                              ),
                              const SizedBox(height: Space.m),
                              Wrap(
                                spacing: Space.s,
                                runSpacing: Space.s,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  FilterChip(
                                    label: Text(l.ageGroupsOpenBelow),
                                    selected: _openBelow,
                                    onSelected: _saving ? null : (v) => setState(() => _openBelow = v),
                                  ),
                                  FilterChip(
                                    label: Text(l.ageGroupsOpenAbove),
                                    selected: _openAbove,
                                    onSelected: _saving ? null : (v) => setState(() => _openAbove = v),
                                  ),
                                ],
                              ),
                              if (generatorError != null) ...[
                                const SizedBox(height: Space.m),
                                InlineMessage(generatorError),
                              ],
                              const SizedBox(height: Space.m),
                              OutlinedButton.icon(
                                onPressed: _saving ? null : _generate,
                                icon: const Icon(Icons.auto_awesome),
                                label: Text(l.ageGroupsGenerateAction),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: Space.l),

                      // --- Draft groups ---
                      SectionHeader(l.ageGroupsList, subtitle: l.ageGroupsDraftSubtitle),
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_rows.isEmpty)
                              Padding(
                                padding: const EdgeInsets.all(Space.m),
                                child: Text(l.ageGroupsDraftEmpty,
                                    style: muted),
                              ),
                            for (var i = 0; i < _rows.length; i++) ...[
                              if (i > 0) const Divider(),
                              _rowView(i, groups[i], invalid: i == invalidRow, muted: muted, counts: counts),
                              if (i == invalidRow)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(Space.m, 0, Space.m, Space.m),
                                  child: InlineMessage(error!),
                                ),
                            ],
                            const Divider(),
                            Padding(
                              padding: const EdgeInsets.all(Space.s),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: _saving ? null : _addRow,
                                  icon: const Icon(Icons.add),
                                  label: Text(l.ageGroupsAdd),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (counts != null && counts.unassigned > 0) ...[
                        const SizedBox(height: Space.m),
                        InlineMessage(
                          l.ageGroupsUnassigned(counts.unassigned),
                          kind: MessageKind.warning,
                          detail: l.ageGroupsUnassignedDetail,
                        ),
                      ] else if (error == null && gaps.isNotEmpty) ...[
                        const SizedBox(height: Space.m),
                        InlineMessage(
                          l.ageGroupsGaps(gaps.join(', ')),
                          kind: MessageKind.warning,
                          detail: l.ageGroupsGapsDetail,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // --- Actions: always visible, not scrolled away ---
        Material(
          color: scheme.surfaceContainerLowest,
          child: DecoratedBox(
            decoration: BoxDecoration(border: Border(top: BorderSide(color: scheme.outlineVariant))),
            child: Padding(
              padding: pagePadding(context, top: Space.m, bottom: Space.m),
              child: ContentWidth(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        error != null
                            ? l.ageGroupsFixToSave
                            : l.ageGroupsNotSaved(_rows.length),
                        style: muted,
                      ),
                    ),
                    TextButton(onPressed: _saving ? null : widget.onCancel, child: Text(l.actionCancel)),
                    const SizedBox(width: Space.s),
                    FilledButton(
                      onPressed: error == null && !_saving ? _save : null,
                      child: BusyLabel(busy: _saving, label: _saving ? l.saving : l.ageGroupsSave),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _rowView(int i, AgeGroup group, {required bool invalid, TextStyle? muted, AgeGroupCounts? counts}) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.s + Space.xs),
      child: Row(
        children: [
          SizedBox(
            width: 72,
            child: Text(l.ageGroupNumber(i + 1),
                style: theme.textTheme.titleSmall?.copyWith(fontFeatures: tabularFigures)),
          ),
          _numberField(_rows[i].min, l.ageGroupFrom, hint: l.ageGroupOpenHint, invalid: invalid),
          const ExcludeSemantics(
            child: Padding(padding: EdgeInsets.symmetric(horizontal: Space.s), child: Text('–')),
          ),
          _numberField(_rows[i].max, l.ageGroupTo, hint: l.ageGroupOpenHint, invalid: invalid),
          const SizedBox(width: Space.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ageGroupLabel(l, group),
                    style: theme.textTheme.titleSmall?.copyWith(fontFeatures: tabularFigures)),
                Text(birthYearsLabel(l, group, widget.referenceYear),
                    style: muted?.copyWith(fontFeatures: tabularFigures)),
              ],
            ),
          ),
          if (counts != null) AgeGroupCountLabel(female: counts.female[i], male: counts.male[i]),
          IconButton(
            tooltip: l.ageGroupRemove(i + 1),
            icon: const Icon(Icons.delete_outline),
            onPressed: _saving ? null : () => _removeRow(i),
          ),
        ],
      ),
    );
  }
}

/// "3 female · 5 male" for one age group.
class AgeGroupCountLabel extends StatelessWidget {
  const AgeGroupCountLabel({super.key, required this.female, required this.male});

  final int female;
  final int male;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final empty = female + male == 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.s),
      child: Text(
        empty ? context.l10n.ageGroupNoSwimmers : context.l10n.ageGroupCounts(female, male),
        style: theme.textTheme.bodyMedium?.copyWith(
          fontFeatures: tabularFigures,
          color: empty ? theme.colorScheme.onSurfaceVariant : null,
        ),
      ),
    );
  }
}
