import 'package:material_ui/material_ui.dart';

import '../../domain/results.dart';
import '../../generated/tempo/v1/result.pb.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';
import '../../widgets/time_text.dart';

/// Input for one result. Saves on Enter and when the field loses focus; an
/// emptied field clears the result. Call [ResultFieldState.commit] before the
/// field is removed, or what was typed is lost.
class ResultField extends StatefulWidget {
  const ResultField({
    super.key,
    required this.result,
    required this.label,
    required this.onSave,
    required this.onSubmitted,
    this.confirm,
  });

  final Result? result;

  /// What screen readers announce.
  final String label;

  /// Saves [entry] (null: clear). False if it failed.
  final Future<bool> Function(ResultEntry? entry) onSave;

  /// Enter was pressed on valid input.
  final VoidCallback onSubmitted;

  /// Null if [entry] can be saved right away; otherwise asks the user, and
  /// false keeps the input for correction.
  final Future<bool>? Function(ResultEntry entry)? confirm;

  @override
  State<ResultField> createState() => ResultFieldState();
}

class ResultFieldState extends State<ResultField> {
  final _focusNode = FocusNode();
  late final _controller = TextEditingController(text: _stored);

  /// The text the field had when it last matched the stored result; anything
  /// else was typed by the user and is not saved yet.
  late String _synced;

  bool _invalid = false;

  /// The commit under way; the question it asks takes the focus, which would
  /// otherwise start another one.
  Future<bool>? _pending;

  String get _stored => widget.result == null ? '' : resultText(widget.result!);

  @override
  void initState() {
    super.initState();
    _synced = _controller.text;
    _focusNode.addListener(_focusChanged);
  }

  @override
  void didUpdateWidget(ResultField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.result == null ? '' : resultText(oldWidget.result!);
    // A change from elsewhere, unless the user is typing something else.
    if (_stored != before && _controller.text == _synced) _show(_stored);
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _show(String text) {
    _synced = text;
    _controller.text = text;
    _invalid = false;
  }

  /// Moves the cursor here, with the text selected.
  void focus() {
    _focusNode.requestFocus();
    _selectAll();
  }

  void unfocus() => _focusNode.unfocus();

  // Typing replaces the old value.
  void _selectAll() => _controller.selection = TextSelection(baseOffset: 0, extentOffset: _controller.text.length);

  void _focusChanged() {
    if (_focusNode.hasFocus) {
      _selectAll();
    } else {
      commit();
    }
  }

  /// Saves what was typed. False if it is not a valid result or the user
  /// wants to correct it.
  Future<bool> commit() => _pending ??= _commit().whenComplete(() => _pending = null);

  Future<bool> _commit() async {
    final text = _controller.text.trim();
    if (text == _synced) return true;
    final current = widget.result;
    final entry = parseResult(text);
    if (text.isNotEmpty && entry == null) {
      setState(() => _invalid = true);
      return false;
    }
    final unchanged = entry == null
        ? current == null
        // Also keeps the reason of a disqualification when "DSQ" is retyped.
        : current != null && current.status == entry.status && current.timeMs == entry.timeMs;
    // Kept here: the field may be gone once the question is answered.
    final save = widget.onSave;
    if (!unchanged && entry != null) {
      final confirmed = widget.confirm?.call(entry);
      if (confirmed != null) {
        if (!await confirmed) {
          if (mounted) focus();
          return false;
        }
        if (!mounted) {
          save(entry);
          return true;
        }
      }
    }
    setState(() => _show(entry == null
        ? ''
        : resultText(Result(status: entry.status, timeMs: entry.timeMs))));
    if (!unchanged) {
      save(entry).then((saved) {
        if (!saved && mounted) setState(() => _show(_stored));
      });
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Saved: the time itself, no box. Empty: a line to type on. Being
    // edited: the box (ui-review 6.2).
    final text = _controller.text.trim().toUpperCase();
    final saved = text.isNotEmpty && text == _synced.toUpperCase() && !_invalid;
    final statusColor = switch (text) {
      'DSQ' when saved => scheme.error,
      'DNS' || 'DNF' when saved => scheme.onSurfaceVariant,
      _ => null,
    };
    final radius = BorderRadius.circular(8);
    return Semantics(
      label: widget.label,
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        textAlign: TextAlign.end,
        style: TimeText.style(context, color: statusColor),
        decoration: InputDecoration(
          isDense: true,
          filled: false,
          // A heat of 10 lanes has to fit on a laptop screen.
          contentPadding: const EdgeInsets.symmetric(horizontal: Space.s + Space.xs, vertical: Space.s),
          hintText: 'm:ss.hh',
          // Muted, so that it does not look like a time.
          hintStyle: TextStyle(color: scheme.outline, fontWeight: FontWeight.w400),
          enabledBorder: saved
              ? OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none)
              : UnderlineInputBorder(borderSide: BorderSide(color: scheme.outlineVariant)),
          focusedBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: scheme.primary, width: 2)),
          errorBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: scheme.error)),
          focusedErrorBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide(color: scheme.error, width: 2)),
          errorText: _invalid ? context.l10n.resultInvalid : null,
        ),
        // Rebuilds for the look: saved or not.
        onChanged: (_) => setState(() => _invalid = false),
        // Replaces the default, which would drop the focus.
        onEditingComplete: () {},
        onSubmitted: (_) async {
          if (await commit() && mounted) widget.onSubmitted();
        },
      ),
    );
  }
}
