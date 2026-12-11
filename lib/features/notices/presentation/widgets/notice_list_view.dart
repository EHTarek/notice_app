import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_context.dart';
import '../controllers/notice_actions.dart';
import '../controllers/notice_board_controller.dart';
import '../controllers/notice_view_controllers.dart';
import 'notice_card.dart';
import 'notice_filter_bar.dart';
import 'notice_state_views.dart';

/// The loaded state: chips + pull-to-refresh list (or the right empty view).
class NoticeListView extends ConsumerWidget {
  const NoticeListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasAnyNotice = ref.watch(
      noticeBoardProvider.select((s) => s.value?.notices.isNotEmpty ?? false),
    );
    final notices = ref.watch(visibleNoticesProvider);
    final filter = ref.watch(noticeFilterSelectionProvider);
    final expandedId = ref.watch(expandedNoticeProvider);
    final actions = NoticeActions(ref, context);
    final spacing = context.spacing;

    // Nothing at all: match the wireframe and show only the empty message.
    if (!hasAnyNotice) {
      return RefreshIndicator(
        onRefresh: actions.refresh,
        child: const NoticesEmptyView(),
      );
    }

    return Column(
      children: [
        const NoticeFilterBar(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: actions.refresh,
            child: notices.isEmpty
                ? NoticesFilterEmptyView(filter: filter)
                : ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      spacing.lg,
                      0,
                      spacing.lg,
                      spacing.xxl,
                    ),
                    itemCount: notices.length,
                    separatorBuilder: (_, _) => SizedBox(height: spacing.sm),
                    itemBuilder: (context, index) {
                      final notice = notices[index];
                      return _SwipeToToggleRead(
                        key: ValueKey(notice.id),
                        isRead: notice.isRead,
                        onSwipe: () => actions.swipeToggleRead(notice.id),
                        child: NoticeCard(
                          notice: notice,
                          expanded: notice.id == expandedId,
                          onTap: () => actions.toggleOpen(notice.id),
                          onOpenLink: actions.openLink,
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

/// Swipe either way to flip read/unread. The card springs back instead of
/// leaving the list. Swiping is a shortcut, not a delete.
class _SwipeToToggleRead extends StatelessWidget {
  const _SwipeToToggleRead({
    super.key,
    required this.isRead,
    required this.onSwipe,
    required this.child,
  });

  final bool isRead;
  final VoidCallback onSwipe;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: key!,
      direction: DismissDirection.horizontal,
      dismissThresholds: const {
        DismissDirection.startToEnd: 0.3,
        DismissDirection.endToStart: 0.3,
      },
      confirmDismiss: (_) async {
        onSwipe();
        return false;
      },
      background: _SwipeBackground(isRead: isRead, alignEnd: false),
      secondaryBackground: _SwipeBackground(isRead: isRead, alignEnd: true),
      child: child,
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({required this.isRead, required this.alignEnd});

  final bool isRead;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    final colors = context.colors;
    final children = [
      Icon(
        isRead ? Icons.mark_email_unread_outlined : Icons.drafts_outlined,
        color: colors.primary,
      ),
      SizedBox(width: spacing.sm),
      Text(
        context.tr(
          isRead ? 'notices.swipe_mark_unread' : 'notices.swipe_mark_read',
        ),
        style: context.textStyles.labelLarge?.copyWith(color: colors.primary),
      ),
    ];
    return Container(
      padding: EdgeInsets.symmetric(horizontal: spacing.xl),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(spacing.radiusMd),
      ),
      alignment: alignEnd
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: alignEnd ? children.reversed.toList() : children,
      ),
    );
  }
}

/// Kept separate so the app bar can rebuild it alone when the count changes.
class MarkAllReadButton extends ConsumerWidget {
  const MarkAllReadButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enabled = ref.watch(canMarkAllReadProvider);
    return TextButton(
      onPressed: enabled
          ? () => unawaited(NoticeActions(ref, context).markAllRead())
          : null,
      child: Text(context.tr('notices.mark_all_read')),
    );
  }
}
