import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_app/core/mock/mock_notice_server.dart';
import 'package:notice_app/core/network/api_urls.dart';
import 'package:notice_app/features/notices/data/datasources/notices_remote_data_source.dart';
import 'package:notice_app/features/notices/data/datasources/read_state_local_data_source.dart';
import 'package:notice_app/features/notices/data/repositories/notices_repository_impl.dart';
import 'package:notice_app/features/notices/domain/failures/notice_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Runs the real repository + datasources against the real mock server
/// (from the bundled JSON), with no delays.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const noDelay = MockServerConfig(
    loadDelay: Duration.zero,
    saveDelay: Duration.zero,
  );

  late SharedPreferences prefs;
  late bool failNextSave;
  late bool failNextLoad;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    failNextSave = false;
    failNextLoad = false;
  });

  NoticesRepositoryImpl buildRepository() {
    bool take(bool Function() read, void Function() clear) {
      final value = read();
      if (value) clear();
      return value;
    }

    final server = MockNoticeServer(
      config: noDelay,
      controls: MockServerControls(
        takeFailNextLoad: () =>
            take(() => failNextLoad, () => failNextLoad = false),
        takeFailNextSave: () =>
            take(() => failNextSave, () => failNextSave = false),
        takeEmptyNextLoad: () => false,
      ),
    );
    final dio = Dio(BaseOptions(baseUrl: ApiUrls.baseUrl))
      ..httpClientAdapter = server;
    return NoticesRepositoryImpl(
      NoticesRemoteDataSource(dio),
      ReadStateLocalDataSource(prefs),
    );
  }

  test('serves the 12 bilingual notices newest first', () async {
    final notices = await buildRepository().fetchNotices();

    expect(notices, hasLength(12));
    expect(notices.every((n) => n.title.bn.isNotEmpty), isTrue);
    for (var i = 1; i < notices.length; i++) {
      expect(
        notices[i - 1].publishedAt.isAfter(notices[i].publishedAt) ||
            notices[i - 1].publishedAt == notices[i].publishedAt,
        isTrue,
      );
    }
  });

  test('unread filter returns only unread notices', () async {
    final notices = await buildRepository().fetchNotices(unreadOnly: true);
    expect(notices, isNotEmpty);
    expect(notices.every((n) => !n.isRead), isTrue);
  });

  test('after a successful read the next GET returns the new state', () async {
    final repository = buildRepository();
    await repository.markRead('n_001');

    final notices = await repository.fetchNotices();
    expect(notices.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
  });

  test('read state survives a restart (new server, same storage)', () async {
    await buildRepository().markRead('n_001');

    // A brand-new mock server has forgotten everything...
    final afterRestart = await buildRepository().fetchNotices();
    // ...but local storage remembers.
    expect(afterRestart.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
  });

  test('a failed save throws a domain failure and stores nothing', () async {
    final repository = buildRepository();
    failNextSave = true;

    await expectLater(
      repository.markRead('n_001'),
      throwsA(isA<NoticeServerFailure>()),
    );
    expect(prefs.getString(ReadStateLocalDataSource.storageKey), isNull);

    // The switch fires once only: the retry goes through.
    await repository.markRead('n_001');
  });

  test('a failed load throws a domain failure once', () async {
    final repository = buildRepository();
    failNextLoad = true;

    await expectLater(repository.fetchNotices(), throwsA(isA<NoticeFailure>()));
    expect(await repository.fetchNotices(), hasLength(12));
  });

  test('mark all read reaches the server and local storage', () async {
    final repository = buildRepository();
    final unreadIds = (await repository.fetchNotices(unreadOnly: true))
        .map((n) => n.id);

    await repository.markAllRead(unreadIds);

    expect(await repository.fetchNotices(unreadOnly: true), isEmpty);
    expect(await buildRepository().fetchNotices(unreadOnly: true), isEmpty);
  });
}
