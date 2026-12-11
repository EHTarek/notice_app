import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/failures/notice_failure.dart';
import '../../domain/repositories/notices_repository.dart';
import '../state/notice_board_state.dart';

part 'notice_board_controller.g.dart';

/// What happened to a save, so the UI knows whether to offer Retry.
enum SaveOutcome {
  /// The server accepted it.
  saved,

  /// The server refused or was unreachable. The change has been rolled back.
  failed,

  /// Nothing was sent: a save for this notice was already running (double
  /// tap) or there was nothing to change.
  skipped,
}

/// Owns the notice list and every change to it.
///
/// Read changes are *optimistic*: state flips first, then the server is told.
/// If the server says no, exactly the notices this call changed are flipped
/// back. That is what makes the unread badge count down "at once" while
/// still being honest when a save fails.
@Riverpod(keepAlive: true)
class NoticeBoard extends _$NoticeBoard {
  NoticesRepository get _repository => ref.read(noticesRepositoryProvider);

  @override
  Future<NoticeBoardState> build() async {
    final notices = await ref.watch(noticesRepositoryProvider).fetchNotices();
    return NoticeBoardState(notices: notices);
  }

  /// Full reload from the error view: shows the skeleton again.
  void retryLoad() => ref.invalidateSelf();

  /// Pull-to-refresh. Keeps the current list on screen and returns false on
  /// failure (so the UI can show a snackbar) instead of replacing the list
  /// with an error page the student didn't ask for.
  Future<bool> refresh() async {
    if (state.value == null) {
      retryLoad();
      try {
        await future;
        return true;
      } on NoticeFailure {
        return false;
      }
    }

    try {
      final fresh = await _repository.fetchNotices();
      final current = state.value;
      if (!ref.mounted || current == null) return true;
      state = AsyncData(current.copyWith(notices: current.reconcile(fresh)));
      return true;
    } on NoticeFailure {
      return false;
    }
  }

  /// Opening an unread notice calls this.
  Future<SaveOutcome> markRead(String id) => _setRead(id, isRead: true);

  /// Swipe on a read notice (and Undo of a swipe-to-read) calls this.
  Future<SaveOutcome> markUnread(String id) => _setRead(id, isRead: false);

  Future<SaveOutcome> _setRead(String id, {required bool isRead}) async {
    final current = state.value;
    if (current == null || current.isSaving(id)) return SaveOutcome.skipped;
    final notice = current.byId(id);
    if (notice == null || notice.isRead == isRead) return SaveOutcome.skipped;

    // 1. Optimistic: flip it now and remember the save is in flight.
    state = AsyncData(
      current
          .withReadState({id}, isRead: isRead)
          .copyWith(pendingSaves: {...current.pendingSaves, id: isRead}),
    );

    try {
      isRead
          ? await _repository.markRead(id)
          : await _repository.markUnread(id);
      _settle(id);
      return SaveOutcome.saved;
    } on NoticeFailure {
      // 2. Roll back only this notice; anything else that changed meanwhile
      //    is left alone.
      _settle(id, rollbackTo: !isRead);
      return SaveOutcome.failed;
    }
  }

  void _settle(String id, {bool? rollbackTo}) {
    final current = state.value;
    if (!ref.mounted || current == null) return;
    var next = current.copyWith(
      pendingSaves: {...current.pendingSaves}..remove(id),
    );
    if (rollbackTo != null) {
      next = next.withReadState({id}, isRead: rollbackTo);
    }
    state = AsyncData(next);
  }

  /// "Mark all read". Skipped while any other save is running so two
  /// rollbacks can never fight over the same notice.
  Future<SaveOutcome> markAllRead() async {
    final current = state.value;
    if (current == null || !current.canMarkAllRead) return SaveOutcome.skipped;

    final ids = {
      for (final n in current.notices)
        if (!n.isRead) n.id,
    };
    state = AsyncData(
      current.withReadState(ids, isRead: true).copyWith(markingAllIds: ids),
    );

    try {
      await _repository.markAllRead(ids);
      _settleAll();
      return SaveOutcome.saved;
    } on NoticeFailure {
      _settleAll(rollback: ids);
      return SaveOutcome.failed;
    }
  }

  void _settleAll({Set<String>? rollback}) {
    final current = state.value;
    if (!ref.mounted || current == null) return;
    var next = current.copyWith(markingAllIds: const {});
    if (rollback != null) next = next.withReadState(rollback, isRead: false);
    state = AsyncData(next);
  }
}
