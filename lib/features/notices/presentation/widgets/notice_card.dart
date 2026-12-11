import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/l10n/localized_format.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/entities/notice.dart';
import 'notice_labels.dart';

/// One notice. Tapping it opens it in place (no detail screen).
///
/// Unread vs read is signalled four ways, so it never relies on colour alone:
/// a "New" text label, a heavier title, full vs faded opacity, and the
/// screen-reader status ("Unread" / "Read") at the start of the label.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.expanded,
    required this.onTap,
    required this.onOpenLink,
  });

  final Notice notice;
  final bool expanded;
  final VoidCallback onTap;
  final ValueChanged<Uri> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    final language = context.locale.languageCode;
    final unread = !notice.isRead;

    final title = notice.title.resolve(language);
    final meta =
        '${context.relativeTime(notice.publishedAt)} · '
        '${context.tr(notice.category.labelKey)}';

    // Read notices fade back, but never while open: the student is reading it.
    final faded = !unread && !expanded;

    return Semantics(
      container: true,
      button: true,
      expanded: expanded,
      label: [
        context.tr(unread ? 'notices.status_unread' : 'notices.status_read'),
        title,
        meta,
        if (notice.link != null) context.tr('notices.has_attachment'),
      ].join('. '),
      onTapHint: context.tr(
        expanded ? 'notices.tap_to_close' : 'notices.tap_to_open',
      ),
      child: Material(
        color: colors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radiusMd),
          side: BorderSide(
            color: expanded ? colors.primary : colors.outlineVariant,
            width: expanded ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(spacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: faded ? context.noticeColors.readOpacity : 1,
                    child: _Header(
                      notice: notice,
                      title: title,
                      meta: meta,
                      unread: unread,
                    ),
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: expanded
                      ? _Body(
                          notice: notice,
                          language: language,
                          onOpenLink: onOpenLink,
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.notice,
    required this.title,
    required this.meta,
    required this.unread,
  });

  final Notice notice;
  final String title;
  final String meta;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    final text = context.textStyles;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: spacing.iconTile,
          height: spacing.iconTile,
          decoration: BoxDecoration(
            color: colors.primaryContainer,
            borderRadius: BorderRadius.circular(spacing.radiusSm),
          ),
          child: Icon(notice.category.icon, color: colors.primary, size: 22),
        ),
        SizedBox(width: spacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall?.copyWith(
                  fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              SizedBox(height: spacing.xxs),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (notice.link != null) ...[
                    SizedBox(width: spacing.xs),
                    Icon(
                      Icons.attach_file_rounded,
                      size: 14,
                      color: colors.onSurfaceVariant,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (unread) ...[SizedBox(width: spacing.sm), const _NewLabel()],
      ],
    );
  }
}

/// The text "New" in a soft pill: readable without colour, and a clear
/// target for the eye when scanning the right edge of the list.
class _NewLabel extends StatelessWidget {
  const _NewLabel();

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.sm,
        vertical: spacing.xxs,
      ),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(spacing.radiusLg),
      ),
      child: Text(
        context.tr('notices.new_label'),
        style: context.textStyles.labelMedium?.copyWith(
          color: colors.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.notice,
    required this.language,
    required this.onOpenLink,
  });

  final Notice notice;
  final String language;
  final ValueChanged<Uri> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    final link = notice.link;

    return Padding(
      // Indented to line up with the title, not the icon.
      padding: EdgeInsets.only(
        top: spacing.md,
        left: spacing.iconTile + spacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notice.body.resolve(language),
            style: context.textStyles.bodyMedium?.copyWith(height: 1.45),
          ),
          if (link != null) ...[
            SizedBox(height: spacing.md),
            ActionChip(
              avatar: Icon(Icons.attach_file_rounded, color: colors.primary),
              label: Text(_attachmentName(context, link)),
              tooltip: context.tr('notices.attachment'),
              onPressed: () => onOpenLink(link),
            ),
          ],
        ],
      ),
    );
  }

  /// "exam-routine.pdf" reads better than a full URL in a small chip.
  String _attachmentName(BuildContext context, Uri link) {
    final last = link.pathSegments.where((s) => s.isNotEmpty).lastOrNull;
    return last ?? context.tr('notices.attachment');
  }
}
