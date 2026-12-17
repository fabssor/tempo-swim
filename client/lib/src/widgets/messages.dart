import 'package:material_ui/material_ui.dart';

import '../api/api_client.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';

enum MessageKind { info, warning, error }

/// An error in plain words, in the UI language, with what to do; the
/// technical text only for "Details" (requirements §5.13).
typedef PlainError = ({String text, String? details});

PlainError describeError(AppLocalizations l, Object error) {
  // Already in plain words: the client's own rules.
  if (error is String) return (text: error, details: null);
  if (error is ApiException) {
    final details = error.message;
    return switch (error.code) {
      'network' => (text: l.errorUnreachable(error.address ?? '?'), details: details),
      'unknown_endpoint' => (text: l.errorOutdatedServer, details: details),
      'invalid_response' => (text: l.errorNotTempo(error.address ?? '?'), details: details),
      'not_found' => (text: l.errorGone, details: details),
      // The server's rules speak plain English; elsewhere they are a detail.
      'invalid_argument' || 'invalid_json' =>
        l.localeName == 'en' ? (text: details, details: null) : (text: l.errorRejected, details: details),
      _ => (text: l.errorServer, details: details),
    };
  }
  return (text: l.errorUnexpected, details: '$error');
}

/// Shows the technical text of an error, selectable for a bug report.
Future<void> showErrorDetails(BuildContext context, String details) => showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.errorDetailsTitle),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(child: SelectableText(details)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ],
      ),
    );

/// A short message shown next to the thing it is about. Color is always
/// paired with an icon, so the meaning does not depend on color alone.
class InlineMessage extends StatelessWidget {
  const InlineMessage(this.text, {super.key, this.kind = MessageKind.error, this.detail, this.technical});

  final String text;
  final String? detail;

  /// Shown only on request, behind "Details".
  final String? technical;
  final MessageKind kind;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = context.statusColors;
    final (icon, background, foreground) = switch (kind) {
      MessageKind.info => (Icons.info_outline, scheme.secondaryContainer, scheme.onSecondaryContainer),
      MessageKind.warning => (Icons.warning_amber_rounded, status.warningContainer, status.onWarningContainer),
      MessageKind.error => (Icons.error_outline, scheme.errorContainer, scheme.onErrorContainer),
    };
    return Semantics(
      container: true,
      liveRegion: kind == MessageKind.error,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.s + Space.xs),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(8)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(child: Icon(icon, color: foreground, size: 20)),
            const SizedBox(width: Space.s + Space.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text, style: theme.textTheme.bodyMedium?.copyWith(color: foreground, fontWeight: FontWeight.w600)),
                  if (detail != null)
                    Text(detail!, style: theme.textTheme.bodyMedium?.copyWith(color: foreground)),
                  if (technical != null)
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: foreground,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 32),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => showErrorDetails(context, technical!),
                      child: Text(context.l10n.errorDetails),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Placeholder for a list without entries: what is missing and what to do.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.message, this.action});

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: CircleAvatar(
                  radius: 32,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(icon, size: 32, color: theme.colorScheme.onPrimaryContainer),
                ),
              ),
              const SizedBox(height: Space.m),
              Text(title, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
              if (message != null) ...[
                const SizedBox(height: Space.s),
                Text(message!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
              if (action != null) ...[const SizedBox(height: Space.l), action!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows an error from a user action as a snack bar with an icon: what
/// failed and why, in plain words; the technical text behind "Details".
void showError(BuildContext context, String action, Object error) {
  final scheme = Theme.of(context).colorScheme;
  final plain = describeError(context.l10n, error);
  final details = plain.details;
  // Taken now: by the time Details is tapped, [context] may be gone (a
  // closed dialog, another page); the root navigator is still there.
  final navigator = Navigator.of(context, rootNavigator: true);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      backgroundColor: scheme.errorContainer,
      showCloseIcon: true,
      closeIconColor: scheme.onErrorContainer,
      action: details == null
          ? null
          : SnackBarAction(
              label: context.l10n.errorDetails,
              textColor: scheme.onErrorContainer,
              onPressed: () {
                if (navigator.mounted) showErrorDetails(navigator.context, details);
              },
            ),
      content: Row(
        children: [
          Icon(Icons.error_outline, color: scheme.onErrorContainer),
          const SizedBox(width: Space.m),
          Expanded(
            child: Text('$action. ${plain.text}', style: TextStyle(color: scheme.onErrorContainer)),
          ),
        ],
      ),
    ));
}

/// Asks for confirmation of a destructive action. The destructive button is
/// labeled with the action itself, and Cancel gets the initial focus.
Future<bool> confirm(BuildContext context,
    {required String title,
    required String message,
    String? action,
    IconData icon = Icons.delete_forever_outlined,
    bool destructive = true}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return AlertDialog(
        icon: Icon(icon, color: destructive ? scheme.error : scheme.primary),
        title: Text(title),
        content: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Text(message)),
        actions: [
          TextButton(
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.actionCancel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError)
                : null,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action ?? context.l10n.actionDelete),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

/// Content of a button that shows a small spinner while [busy].
class BusyLabel extends StatelessWidget {
  const BusyLabel({super.key, required this.busy, required this.label});

  final bool busy;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (!busy) return Text(label);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
        const SizedBox(width: Space.s),
        Text(label),
      ],
    );
  }
}
