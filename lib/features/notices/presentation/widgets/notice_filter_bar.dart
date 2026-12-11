import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/localized_format.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/entities/notice_filter.dart';
import '../controllers/notice_view_controllers.dart';
import 'notice_labels.dart';

/// All / Unread / category chips, with the unread count badge on "Unread".
class NoticeFilterBar extends ConsumerWidget {
  const NoticeFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(noticeFilterSelectionProvider);
    final unread = ref.watch(unreadCountProvider);
    final spacing = context.spacing;
    final colors = context.colors;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        spacing.lg,
        spacing.xs,
        spacing.lg,
        spacing.md,
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          children: [
            for (final filter in NoticeFilter.values)
              ChoiceChip(
                selected: filter == selected,
                onSelected: (_) => ref
                    .read(noticeFilterSelectionProvider.notifier)
                    .select(filter),
                labelStyle: context.textStyles.labelLarge?.copyWith(
                  color: filter == selected
                      ? colors.onPrimary
                      : colors.onSurface,
                  fontWeight: filter == selected ? FontWeight.w600 : null,
                ),
                label: filter == NoticeFilter.unread
                    ? _UnreadLabel(count: unread, selected: filter == selected)
                    : Text(context.tr(filter.labelKey)),
              ),
          ],
        ),
      ),
    );
  }
}

class _UnreadLabel extends StatelessWidget {
  const _UnreadLabel({required this.count, required this.selected});

  final int count;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(context.tr(NoticeFilter.unread.labelKey)),
        if (count > 0) ...[
          SizedBox(width: spacing.xs + spacing.xxs),
          Semantics(
            label: context.tr(
              'notices.unread_count_semantics',
              namedArgs: {'count': context.localizedNumber(count)},
            ),
            child: ExcludeSemantics(
              child: Container(
                constraints: const BoxConstraints(minWidth: 20),
                padding: EdgeInsets.symmetric(
                  horizontal: spacing.xs + spacing.xxs,
                ),
                decoration: BoxDecoration(
                  // Inverted against the chip so the number pops either way.
                  color: selected ? colors.onPrimary : colors.primary,
                  borderRadius: BorderRadius.circular(spacing.radiusLg),
                ),
                child: Text(
                  context.localizedNumber(count),
                  textAlign: TextAlign.center,
                  style: context.textStyles.labelMedium?.copyWith(
                    color: selected ? colors.primary : colors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
