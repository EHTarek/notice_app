import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/failures/notice_failure.dart';
import '../../domain/repositories/notices_repository.dart';
import '../datasources/notices_remote_data_source.dart';
import '../datasources/read_state_local_data_source.dart';

part 'notices_repository_impl.g.dart';

/// Combines the server's notices with the read flags saved on the device.
///
/// Local overrides win over the server's `is_read`: the mock server forgets
/// everything on restart, and the brief requires read state to survive one.
class NoticesRepositoryImpl implements NoticesRepository {
  const NoticesRepositoryImpl(this._remote, this._local);

  final NoticesRemoteDataSource _remote;
  final ReadStateLocalDataSource _local;

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) {
    return _guard(() async {
      final response = await _remote.fetchNotices(unreadOnly: unreadOnly);
      final overrides = _local.readOverrides();

      final notices = [
        for (final dto in response.notices)
          _applyOverride(dto.toDomain(), overrides),
      ];
      // Re-filter: a local "read" override can make a server-unread notice read.
      if (unreadOnly) notices.removeWhere((n) => n.isRead);
      notices.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
      return notices;
    });
  }

  @override
  Future<void> markRead(String id) => _guard(() async {
    await _remote.markRead(id);
    await _local.saveReadStates({id: true});
  });

  @override
  Future<void> markUnread(String id) => _guard(() async {
    await _remote.markUnread(id);
    await _local.saveReadStates({id: false});
  });

  @override
  Future<void> markAllRead(Iterable<String> ids) => _guard(() async {
    await _remote.markAllRead();
    await _local.saveReadStates({for (final id in ids) id: true});
  });

  Notice _applyOverride(Notice notice, Map<String, bool> overrides) {
    final saved = overrides[notice.id];
    return saved == null ? notice : notice.copyWith(isRead: saved);
  }

  /// The one place transport errors become domain failures.
  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on DioException catch (e) {
      throw switch (e.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => const NoticeOfflineFailure(),
        DioExceptionType.badResponse => NoticeServerFailure(
          e.response?.statusCode,
        ),
        _ => NoticeUnexpectedFailure(e),
      };
    } on NoticeFailure {
      rethrow;
    } on Object catch (e) {
      // Malformed JSON etc. Still a failure the UI can recover from.
      throw NoticeUnexpectedFailure(e);
    }
  }
}

@Riverpod(keepAlive: true)
NoticesRepository noticesRepositoryImpl(Ref ref) => NoticesRepositoryImpl(
  ref.watch(noticesRemoteDataSourceProvider),
  ref.watch(readStateLocalDataSourceProvider),
);
