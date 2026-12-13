import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Centers [child] in a column of at most [AppTheme.contentMaxWidth], so
/// lists and text do not stretch across wide desktop windows.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth = AppTheme.contentMaxWidth});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
    );
  }
}

/// Horizontal padding that grows with the window width.
EdgeInsets pagePadding(BuildContext context, {double top = Space.l, double bottom = Space.l}) {
  final width = MediaQuery.sizeOf(context).width;
  final side = width >= 1024 ? Space.xl : (width >= 600 ? Space.l : Space.m);
  return EdgeInsets.fromLTRB(side, top, side, bottom);
}

/// Title of a section inside a page, with optional trailing widget.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(header: true, child: Text(title, style: theme.textTheme.titleLarge)),
                if (subtitle != null)
                  Text(subtitle!,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
