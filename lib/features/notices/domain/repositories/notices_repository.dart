import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../entities/notice.dart';

part 'notices_repository.g.dart';

/// The contract the presentation layer depends on.
///
/// Every method throws a `NoticeFailure` on failure, so controllers handle
/// errors with one `on NoticeFailure` clause and never see Dio.
abstract interface class NoticesRepository {
  /// Notices newest-first, with locally saved read flags applied.
  Future<List<Notice>> fetchNotices({bool unreadOnly = false});

  Future<void> markRead(String id);

  Future<void> markUnread(String id);

  /// Marks everything read on the server. [ids] are the notices the client
  /// believes it is changing; they are what gets saved locally.
  Future<void> markAllRead(Iterable<String> ids);
}

/// Declared here (domain) but implemented in the data layer and wired up in
/// `lib/app/app_dependencies.dart`.
///
/// This is what lets screens and controllers depend on the *interface* only,
/// so the presentation layer never imports `data/`.
@Riverpod(keepAlive: true)
NoticesRepository noticesRepository(Ref ref) {
  throw UnimplementedError(
    'noticesRepositoryProvider is bound in app_dependencies.dart',
  );
}
