import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_filter.dart';
import 'notice_board_controller.dart';

part 'notice_view_controllers.g.dart';

/// The active filter chip.
@riverpod
class NoticeFilterSelection extends _$NoticeFilterSelection {
  @override
  NoticeFilter build() => NoticeFilter.all;

  void select(NoticeFilter filter) {
    if (filter == state) return;
    state = filter;
    // A notice opened under another filter shouldn't follow the student around.
    ref.read(expandedNoticeProvider.notifier).collapse();
  }
}

/// Which notice is open in place. Only one at a time, so the list stays
/// scannable and the open card is never far from the student's thumb.
@riverpod
class ExpandedNotice extends _$ExpandedNotice {
  @override
  String? build() => null;

  /// Opens [id] (closing any other) or closes it if it was open.
  /// Returns true when [id] is now open.
  bool toggle(String id) {
    state = state == id ? null : id;
    return state == id;
  }

  /// Closes [id], or whatever is open when [id] is null.
  void collapse([String? id]) {
    if (id == null || state == id) state = null;
  }
}

/// The notices to draw for the active filter.
///
/// The open notice always stays in the list, even once it no longer matches.
/// Otherwise opening a notice under "Unread" would mark it read and make it
/// vanish mid-read.
@riverpod
List<Notice> visibleNotices(Ref ref) {
  final notices =
      ref.watch(noticeBoardProvider.select((s) => s.value?.notices)) ??
      const <Notice>[];
  final filter = ref.watch(noticeFilterSelectionProvider);
  final expandedId = ref.watch(expandedNoticeProvider);
  return [
    for (final n in notices)
      if (filter.matches(n) || n.id == expandedId) n,
  ];
}

/// The unread badge. Derived from the list, so it updates in the same frame
/// as the optimistic change.
@riverpod
int unreadCount(Ref ref) =>
    ref.watch(noticeBoardProvider.select((s) => s.value?.unreadCount ?? 0));

/// Whether "Mark all read" can be pressed right now.
@riverpod
bool canMarkAllRead(Ref ref) => ref.watch(
  noticeBoardProvider.select((s) => s.value?.canMarkAllRead ?? false),
);
