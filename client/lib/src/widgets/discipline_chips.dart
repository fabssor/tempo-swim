import 'package:fixnum/fixnum.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/disciplines.dart';
import '../generated/tempo/v1/competition.pb.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';

/// The row of chips that picks the discipline of a page.
class DisciplineChips extends StatelessWidget {
  const DisciplineChips({
    super.key,
    required this.disciplines,
    required this.selected,
    required this.onSelected,
    this.checked,
    this.extraLabel,
    this.selectedKey,
  });

  final List<Discipline> disciplines;

  /// Null selects the extra chip.
  final Int64? selected;
  final void Function(Int64? disciplineId) onSelected;

  /// Marks a discipline with a checkmark (what it means depends on the page).
  final bool Function(Discipline discipline)? checked;

  /// An additional chip after the disciplines, e.g. the overall ranking.
  final String? extraLabel;

  /// Given to the selected chip, to scroll it into view.
  final Key? selectedKey;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    ChoiceChip chip(String label, Int64? id, {bool check = false}) {
      final isSelected = id == selected;
      return ChoiceChip(
        key: isSelected ? selectedKey : null,
        label: Text(label),
        // A solid fill, so that the selection stands out among the checks.
        selectedColor: scheme.primary,
        labelStyle: isSelected ? TextStyle(color: scheme.onPrimary) : null,
        // The chip's own selection checkmark would look like the page's check,
        // so the fill alone shows the selection.
        showCheckmark: false,
        avatar: check ? Icon(Icons.check, size: 18, color: isSelected ? scheme.onPrimary : scheme.primary) : null,
        selected: isSelected,
        onSelected: (_) => onSelected(id),
      );
    }

    return Wrap(
      spacing: Space.s,
      runSpacing: Space.s,
      children: [
        for (final d in disciplines) chip(disciplineName(l, d), d.id, check: checked?.call(d) ?? false),
        if (extraLabel != null) chip(extraLabel!, null),
      ],
    );
  }
}
