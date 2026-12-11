import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/notice_board_controller.dart';
import '../widgets/notice_list_skeleton.dart';
import '../widgets/notice_list_view.dart';
import '../widgets/notice_state_views.dart';
import '../widgets/settings_menu.dart';

enum _Phase { loading, error, loaded }

/// The app's single screen.
///
/// Picks one of three bodies: skeleton (first load), error (first load
/// failed), or the list. Once notices are on screen they stay there, so later
/// refresh failures become a snackbar instead of an error page.
class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final board = ref.watch(noticeBoardProvider);
    final phase = board.hasValue
        ? _Phase.loaded
        // Checked before hasError: a Retry keeps the old error around while
        // loading, and the student should see the skeleton, not the error.
        : board.isLoading
        ? _Phase.loading
        : _Phase.error;
    final showMarkAll =
        phase == _Phase.loaded && board.requireValue.notices.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('notices.title')),
        actions: [
          if (showMarkAll) const MarkAllReadButton(),
          const SettingsMenu(),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: KeyedSubtree(
          key: ValueKey(phase),
          child: switch (phase) {
            _Phase.loading => const NoticeListSkeleton(),
            _Phase.error => NoticesErrorView(
              onRetry: ref.read(noticeBoardProvider.notifier).retryLoad,
            ),
            _Phase.loaded => const NoticeListView(),
          },
        ),
      ),
    );
  }
}
