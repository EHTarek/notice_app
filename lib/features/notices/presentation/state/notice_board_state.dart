import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice.dart';

part 'notice_board_state.freezed.dart';

/// Everything the notice list needs, including saves that are still in
/// flight.
///
/// Tracking in-flight saves *in state* (not in private fields) does two jobs:
/// it is the double-tap guard, and the UI can react to it (e.g. "Mark all
/// read" disables itself while a save is running).
@freezed
abstract class NoticeBoardState with _$NoticeBoardState {
  const NoticeBoardState._();

  const factory NoticeBoardState({
    required List<Notice> notices,

    /// Single-notice saves in flight: id → the read flag being saved.
    @Default(<String, bool>{}) Map<String, bool> pendingSaves,

    /// Notices being changed by an in-flight "Mark all read".
    @Default(<String>{}) Set<String> markingAllIds,
  }) = _NoticeBoardState;

  int get unreadCount => notices.where((n) => !n.isRead).length;

  bool get isMarkingAll => markingAllIds.isNotEmpty;

  bool get canMarkAllRead =>
      unreadCount > 0 && !isMarkingAll && pendingSaves.isEmpty;

  bool isSaving(String id) =>
      pendingSaves.containsKey(id) || markingAllIds.contains(id);

  Notice? byId(String id) => notices.where((n) => n.id == id).firstOrNull;

  NoticeBoardState withReadState(Set<String> ids, {required bool isRead}) =>
      copyWith(
        notices: [
          for (final n in notices)
            ids.contains(n.id) ? n.copyWith(isRead: isRead) : n,
        ],
      );

  /// Lays the optimistic changes that haven't been confirmed yet over a fresh
  /// server list, so a pull-to-refresh can't briefly flip a just-opened
  /// notice back to unread.
  List<Notice> reconcile(List<Notice> fresh) => [
    for (final n in fresh)
      if (pendingSaves[n.id] case final pending?)
        n.copyWith(isRead: pending)
      else if (markingAllIds.contains(n.id))
        n.copyWith(isRead: true)
      else
        n,
  ];
}
