import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'messages.dart';
import '../l10n/l10n.dart';

export 'messages.dart' show showError, confirm;

/// Shows the data of an [AsyncValue], a spinner while loading for the first
/// time, or the error with a retry button.
///
/// While reloading, the previous data stays visible.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({super.key, required this.value, required this.onRetry, required this.builder});

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    if (value.value case final data?) return builder(data);
    if (value.error case final error?) {
      final plain = describeError(context.l10n, error);
      final details = plain.details;
      return EmptyState(
        icon: Icons.cloud_off_outlined,
        title: context.l10n.errorLoadData,
        message: plain.text,
        action: Wrap(
          spacing: Space.s,
          runSpacing: Space.s,
          alignment: WrapAlignment.center,
          children: [
            if (details != null)
              TextButton(
                onPressed: () => showErrorDetails(context, details),
                child: Text(context.l10n.errorDetails),
              ),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.actionTryAgain),
            ),
          ],
        ),
      );
    }
    return Center(child: CircularProgressIndicator(semanticsLabel: context.l10n.loading));
  }
}
