import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Keeps [child] in a column of at most [AppTheme.contentMaxWidth], so lists
/// and text do not stretch across wide desktop windows. Left aligned, so that
/// pages with and without the limit start at the same place.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth = AppTheme.contentMaxWidth});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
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
  const SectionHeader(this.title, {super.key, this.titleDetail, this.subtitle, this.trailing});

  final String title;

  /// Follows the title on its line, muted: "Heat 3 of 6".
  final String? titleDetail;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: titleDetail == null
              ? Text(title, style: theme.textTheme.titleLarge)
              : Text.rich(
                  TextSpan(text: title, children: [
                    // An en space: one word gap is too tight at this size.
                    TextSpan(
                        text: '\u2002$titleDetail',
                        style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
                  ]),
                  style: theme.textTheme.titleLarge,
                ),
        ),
        if (subtitle != null)
          Text(subtitle!,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.s),
      child: LayoutBuilder(builder: (context, constraints) {
        // Narrow: the actions get their own line.
        if (trailing != null && constraints.maxWidth < 640) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [heading, const SizedBox(height: Space.s), trailing!],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: heading),
            if (trailing != null) ...[const SizedBox(width: Space.m), trailing!],
          ],
        );
      }),
    );
  }
}

/// The layout of a page: a header that stays in place, with title, subtitle
/// and the page's actions (the main one last, as a [FilledButton]), above the
/// scrolling [child].
class SectionPage extends StatelessWidget {
  const SectionPage({
    super.key,
    required this.title,
    this.titleDetail,
    this.subtitle,
    this.actions = const [],
    this.notice,
    required this.child,
  });

  final String title;
  final String? titleDetail;
  final String? subtitle;
  final List<Widget> actions;

  /// A line under the header, e.g. that the setup is locked.
  final Widget? notice;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: pagePadding(context, bottom: 0),
          child: ContentWidth(
            child: SectionHeader(
              title,
              titleDetail: titleDetail,
              subtitle: subtitle,
              trailing: actions.isEmpty ? null : Wrap(spacing: Space.s, runSpacing: Space.s, children: actions),
            ),
          ),
        ),
        if (notice != null)
          Padding(
            padding: pagePadding(context, top: Space.xs, bottom: Space.s),
            child: ContentWidth(child: notice!),
          ),
        Expanded(child: child),
      ],
    );
  }
}
