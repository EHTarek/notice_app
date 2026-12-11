import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_app/features/notices/domain/entities/notice_filter.dart';
import 'package:notice_app/features/notices/domain/failures/notice_failure.dart';
import 'package:notice_app/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_app/features/notices/presentation/controllers/notice_board_controller.dart';
import 'package:notice_app/features/notices/presentation/controllers/notice_view_controllers.dart';

import '../../../helpers/fake_notices_repository.dart';

void main() {
  late FakeNoticesRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeNoticesRepository([
      buildNotice('a'),
      buildNotice('b'),
      buildNotice('c', isRead: true),
    ]);
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [noticesRepositoryProvider.overrideWithValue(repository)],
    );
  });

  NoticeBoard board() => container.read(noticeBoardProvider.notifier);
  int unread() => container.read(unreadCountProvider);
  bool isRead(String id) =>
      container.read(noticeBoardProvider).requireValue.byId(id)!.isRead;

  Future<void> load() => container.read(noticeBoardProvider.future);

  test('loads notices and counts unread', () async {
    await load();
    expect(unread(), 2);
  });

  test(
    'mark read is optimistic: badge drops before the server answers',
    () async {
      await load();
      repository.gate = Completer<void>();

      final save = board().markRead('a');
      expect(isRead('a'), isTrue);
      expect(unread(), 1);

      repository.gate!.complete();
      expect(await save, SaveOutcome.saved);
      expect(isRead('a'), isTrue);
      expect(
        container.read(noticeBoardProvider).requireValue.pendingSaves,
        isEmpty,
      );
    },
  );

  test('a failed save rolls the notice back to unread', () async {
    await load();
    repository.failSaves = true;

    final outcome = await board().markRead('a');

    expect(outcome, SaveOutcome.failed);
    expect(isRead('a'), isFalse);
    expect(unread(), 2);
  });

  test('double tap sends only one save', () async {
    await load();
    repository.gate = Completer<void>();

    final first = board().markRead('a');
    final second = board().markRead('a');

    expect(await second, SaveOutcome.skipped);
    repository.gate!.complete();
    expect(await first, SaveOutcome.saved);
    expect(repository.calls, ['read:a']);
  });

  test('mark all read rolls back exactly the notices it changed', () async {
    await load();
    repository.failSaves = true;

    expect(await board().markAllRead(), SaveOutcome.failed);

    expect(isRead('a'), isFalse);
    expect(isRead('b'), isFalse);
    // Was already read before; must stay read after the rollback.
    expect(isRead('c'), isTrue);
  });

  test('mark all read is blocked while it is already running', () async {
    await load();
    repository.gate = Completer<void>();

    final first = board().markAllRead();
    expect(unread(), 0);
    expect(await board().markAllRead(), SaveOutcome.skipped);

    repository.gate!.complete();
    expect(await first, SaveOutcome.saved);
    expect(repository.calls, ['readAll']);
  });

  test('refresh keeps an in-flight optimistic read', () async {
    await load();
    repository.gate = Completer<void>();
    final save = board().markRead('a');

    // Server still says "a" is unread.
    expect(await board().refresh(), isTrue);
    expect(isRead('a'), isTrue);

    repository.gate!.complete();
    await save;
  });

  test('refresh failure keeps the current list', () async {
    await load();
    repository.fetchFailure = const NoticeOfflineFailure();

    expect(await board().refresh(), isFalse);
    expect(
      container.read(noticeBoardProvider).requireValue.notices,
      hasLength(3),
    );
  });

  test('first load failure surfaces as an error, and retry recovers', () async {
    repository.fetchFailure = const NoticeOfflineFailure();
    await expectLater(load(), throwsA(isA<NoticeOfflineFailure>()));
    expect(container.read(noticeBoardProvider).hasError, isTrue);

    repository.fetchFailure = null;
    board().retryLoad();
    await load();
    expect(container.read(noticeBoardProvider).hasValue, isTrue);
  });

  test(
    'an opened notice stays visible under Unread after it is read',
    () async {
      await load();
      container
          .read(noticeFilterSelectionProvider.notifier)
          .select(NoticeFilter.unread);
      container.read(expandedNoticeProvider.notifier).toggle('a');
      await board().markRead('a');

      final visible = container.read(visibleNoticesProvider).map((n) => n.id);
      expect(visible, containsAll(['a', 'b']));

      container.read(expandedNoticeProvider.notifier).collapse();
      expect(container.read(visibleNoticesProvider).map((n) => n.id), ['b']);
    },
  );
}
