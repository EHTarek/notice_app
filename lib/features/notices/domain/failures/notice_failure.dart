/// Everything that can go wrong when talking to the notices backend, in
/// terms the UI can act on.
///
/// The UI never shows these messages to students (the brief says "no raw
/// error"); it only switches on the type to pick friendly copy.
sealed class NoticeFailure implements Exception {
  const NoticeFailure();
}

/// No network. The student can fix this, so we say so.
final class NoticeOfflineFailure extends NoticeFailure {
  const NoticeOfflineFailure();

  @override
  String toString() => 'NoticeOfflineFailure';
}

/// The server answered with an error status.
final class NoticeServerFailure extends NoticeFailure {
  const NoticeServerFailure(this.statusCode);

  final int? statusCode;

  @override
  String toString() => 'NoticeServerFailure($statusCode)';
}

/// Anything else (bad JSON, timeouts we didn't classify, bugs).
final class NoticeUnexpectedFailure extends NoticeFailure {
  const NoticeUnexpectedFailure([this.cause]);

  final Object? cause;

  @override
  String toString() => 'NoticeUnexpectedFailure($cause)';
}
