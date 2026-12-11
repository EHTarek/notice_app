/// Every endpoint the app calls, in one place.
///
/// Datasources reference these instead of building paths inline, so the API
/// surface of the app can be read (and changed) in a single file.
abstract final class ApiUrls {
  /// `.invalid` is a reserved TLD: even if the mock adapter were removed by
  /// mistake, no request could ever reach a real server.
  static const String baseUrl = 'https://api.notice101.invalid/';

  /// `GET` — all notices. Add `?filter=unread` for unread only.
  static const String notices = 'notices';

  /// `POST` — mark every notice as read.
  static const String markAllRead = 'notices/read-all';

  /// `POST` — mark one notice as read.
  static String markRead(String id) => 'notices/$id/read';

  /// `POST` — mark one notice as unread (used by swipe + undo).
  static String markUnread(String id) => 'notices/$id/unread';
}
