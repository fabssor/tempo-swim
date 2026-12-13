import 'package:material_ui/material_ui.dart';

import '../../domain/results.dart';
import '../../generated/tempo/v1/result.pb.dart';
import '../../l10n/l10n.dart';
import '../../theme/app_theme.dart';

/// Input for one result. Saves on Enter and when the field loses focus; an
/// emptied field clears the result.
class ResultField extends StatefulWidget {
  const ResultField({
    super.key,
    required this.result,
    required this.focusNode,
    required this.label,
    required this.onSave,
    required this.onSubmitted,
  });

  final Result? result;
  final FocusNode focusNode;

  /// What screen readers announce.
  final String label;

  /// Saves [entry] (null: clear). False if it failed.
  final Future<bool> Function(ResultEntry? entry) onSave;

  /// Enter was pressed on valid input.
  final VoidCallback onSubmitted;

  @override
  State<ResultField> createState() => _ResultFieldState();
}

class _ResultFieldState extends State<ResultField> {
  late final _controller = TextEditingController(text: _stored);

  /// The text the field had when it last matched the stored result; anything
  /// else was typed by the user and is not saved yet.
  late String _synced;

  bool _invalid = false;

  String get _stored => widget.result == null ? '' : resultText(widget.result!);

  @override
  void initState() {
    super.initState();
    _synced = _controller.text;
    widget.focusNode.addListener(_focusChanged);
  }

  @override
  void didUpdateWidget(ResultField old) {
    super.didUpdateWidget(old);
    final before = old.result == null ? '' : resultText(old.result!);
    // A change from elsewhere, unless the user is typing something else.
    if (_stored != before && _controller.text == _synced) _show(_stored);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_focusChanged);
    _controller.dispose();
    super.dispose();
  }

  void _show(String text) {
    _synced = text;
    _controller.text = text;
    _invalid = false;
  }

  void _focusChanged() {
    if (widget.focusNode.hasFocus) {
      // Typing replaces the old value.
      _controller.selection = TextSelection(baseOffset: 0, extentOffset: _controller.text.length);
    } else {
      _commit();
    }
  }

  /// Saves what was typed. False if it is not a valid result.
  bool _commit() {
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
    setState(() => _show(entry == null
        ? ''
        : resultText(Result(status: entry.status, timeMs: entry.timeMs))));
    if (!unchanged) {
      widget.onSave(entry).then((saved) {
        if (!saved && mounted) setState(() => _show(_stored));
      });
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.label,
      child: TextField(
        controller: _controller,
        focusNode: widget.focusNode,
        textAlign: TextAlign.end,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontFeatures: tabularFigures),
        decoration: InputDecoration(
          isDense: true,
          hintText: 'm:ss.hh',
          // Muted, so that it does not look like a time.
          hintStyle: TextStyle(color: Theme.of(context).colorScheme.outline, fontWeight: FontWeight.w400),
          errorText: _invalid ? context.l10n.resultInvalid : null,
        ),
        onChanged: (_) {
          if (_invalid) setState(() => _invalid = false);
        },
        // Replaces the default, which would drop the focus.
        onEditingComplete: () {},
        onSubmitted: (_) {
          if (_commit()) widget.onSubmitted();
        },
      ),
    );
  }
}
