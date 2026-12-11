import 'dart:async';

import 'package:notice_app/features/notices/domain/entities/notice.dart';
import 'package:notice_app/features/notices/domain/failures/notice_failure.dart';
import 'package:notice_app/features/notices/domain/repositories/notices_repository.dart';

Notice buildNotice(
  String id, {
  bool isRead = false,
  NoticeCategory category = NoticeCategory.general,
  Duration age = const Duration(hours: 1),
  Uri? link,
}) {
  return Notice(
    id: id,
    category: category,
    title: LocalizedText(en: 'Title $id', bn: 'শিরোনাম $id'),
    body: LocalizedText(en: 'Body $id', bn: 'বিবরণ $id'),
    publishedAt: DateTime.now().subtract(age),
    isRead: isRead,
    link: link,
  );
}

/// A repository whose saves can be held open ([gate]) or made to fail, so
/// tests can observe the optimistic state *before* the server answers.
class FakeNoticesRepository implements NoticesRepository {
  FakeNoticesRepository(this.notices);

  List<Notice> notices;
  NoticeFailure? fetchFailure;
  bool failSaves = false;
  Completer<void>? gate;

  int fetchCalls = 0;
  final List<String> calls = [];

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    fetchCalls++;
    final failure = fetchFailure;
    if (failure != null) throw failure;
    return [
      for (final n in notices)
        if (!unreadOnly || !n.isRead) n,
    ];
  }

  Future<void> _save(String call) async {
    calls.add(call);
    await gate?.future;
    if (failSaves) throw const NoticeServerFailure(503);
  }

  @override
  Future<void> markRead(String id) => _save('read:$id');

  @override
  Future<void> markUnread(String id) => _save('unread:$id');

  @override
  Future<void> markAllRead(Iterable<String> ids) => _save('readAll');
}
