import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/state_message_view.dart';
import '../../domain/entities/notice_filter.dart';

/// No notices at all.
class NoticesEmptyView extends StatelessWidget {
  const NoticesEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    return StateMessageView(
      icon: Icons.campaign_outlined,
      title: context.tr('states.empty_title'),
      message: context.tr('states.empty_body'),
    );
  }
}

/// Notices exist, but none match the active chip.
class NoticesFilterEmptyView extends StatelessWidget {
  const NoticesFilterEmptyView({super.key, required this.filter});

  final NoticeFilter filter;

  @override
  Widget build(BuildContext context) {
    final caughtUp = filter == NoticeFilter.unread;
    return StateMessageView(
      icon: caughtUp ? Icons.task_alt_rounded : Icons.inbox_outlined,
      title: context.tr(
        caughtUp ? 'states.caught_up_title' : 'states.category_empty_title',
      ),
      message: context.tr(
        caughtUp ? 'states.caught_up_body' : 'states.category_empty_body',
      ),
    );
  }
}

/// The first load failed. Friendly copy only, never the raw error.
class NoticesErrorView extends StatelessWidget {
  const NoticesErrorView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return StateMessageView(
      icon: Icons.warning_amber_rounded,
      iconColor: colors.error,
      iconBackground: context.noticeColors.errorTint,
      title: context.tr('states.error_title'),
      message: context.tr('states.error_body'),
      action: FilledButton(
        onPressed: onRetry,
        child: Text(context.tr('states.retry')),
      ),
    );
  }
}
