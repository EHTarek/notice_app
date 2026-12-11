import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/widgets/app_snack_bar.dart';
import '../../domain/entities/notice.dart';
import 'notice_board_controller.dart';
import 'notice_view_controllers.dart';

/// Turns taps and swipes into state changes plus the right snackbar.
///
/// The [NoticeBoard] notifier stays free of `BuildContext`; this thin UI
/// controller is the only place that knows a failed save means "show a
/// snackbar with Retry". Cheap to create, so widgets build one per `build`.
class NoticeActions {
  NoticeActions(this.ref, this.context);

  final WidgetRef ref;
  final BuildContext context;

  NoticeBoard get _board => ref.read(noticeBoardProvider.notifier);

  Notice? _current(String id) => ref.read(noticeBoardProvider).value?.byId(id);

  /// Tap on a card: open it in place and, if it was unread, mark it read.
  Future<void> toggleOpen(String id) async {
    final opened = ref.read(expandedNoticeProvider.notifier).toggle(id);
    final notice = _current(id);
    if (!opened || notice == null || notice.isRead) return;
    await _markRead(id);
  }

  Future<void> _markRead(String id) async {
    final outcome = await _board.markRead(id);
    if (outcome != SaveOutcome.failed || !context.mounted) return;

    // The save was rolled back, so the notice is unread again. Close it so
    // the card goes back to its "New" look (matches the rollback wireframe).
    ref.read(expandedNoticeProvider.notifier).collapse(id);
    AppSnackBar.show(
      context,
      message: context.tr('feedback.mark_read_failed'),
      actionLabel: context.tr('feedback.retry'),
      onAction: () => _markRead(id),
    );
  }

  /// Swipe on a card: flip read/unread right away and offer Undo.
  Future<void> swipeToggleRead(String id, {bool offerUndo = true}) async {
    final notice = _current(id);
    if (notice == null) return;
    final toRead = !notice.isRead;
    unawaited(HapticFeedback.selectionClick());

    // An open notice is a read notice; marking it unread closes it.
    if (!toRead) ref.read(expandedNoticeProvider.notifier).collapse(id);

    final save = toRead ? _board.markRead(id) : _board.markUnread(id);

    if (offerUndo) {
      AppSnackBar.show(
        context,
        message: context.tr(
          toRead ? 'feedback.marked_read' : 'feedback.marked_unread',
        ),
        actionLabel: context.tr('feedback.undo'),
        onAction: () async {
          // Undo only makes sense once the original change has landed.
          if (await save == SaveOutcome.saved) {
            await swipeToggleRead(id, offerUndo: false);
          }
        },
      );
    }

    if (await save != SaveOutcome.failed || !context.mounted) return;
    AppSnackBar.show(
      context,
      message: context.tr(
        toRead ? 'feedback.mark_read_failed' : 'feedback.mark_unread_failed',
      ),
      actionLabel: context.tr('feedback.retry'),
      onAction: () => swipeToggleRead(id, offerUndo: false),
    );
  }

  Future<void> markAllRead() async {
    final outcome = await _board.markAllRead();
    if (outcome != SaveOutcome.failed || !context.mounted) return;
    AppSnackBar.show(
      context,
      message: context.tr('feedback.mark_all_failed'),
      actionLabel: context.tr('feedback.retry'),
      onAction: markAllRead,
    );
  }

  /// Pull-to-refresh. On failure the list stays and a quiet snackbar says
  /// so; pulling again is the retry.
  Future<void> refresh() async {
    final ok = await _board.refresh();
    if (ok || !context.mounted) return;
    if (ref.read(noticeBoardProvider).hasValue) {
      AppSnackBar.show(context, message: context.tr('feedback.refresh_failed'));
    }
  }

  Future<void> openLink(Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      opened = false;
    }
    if (!opened && context.mounted) {
      AppSnackBar.show(context, message: context.tr('feedback.link_failed'));
    }
  }
}
