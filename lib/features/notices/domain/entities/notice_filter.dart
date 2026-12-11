import 'notice.dart';

/// The chips above the list. Exactly one is active at a time, matching the
/// single-row chip group in the wireframe.
enum NoticeFilter {
  all,
  unread,
  exams,
  classes,
  general;

  bool matches(Notice notice) => switch (this) {
    NoticeFilter.all => true,
    NoticeFilter.unread => !notice.isRead,
    NoticeFilter.exams => notice.category == NoticeCategory.exams,
    NoticeFilter.classes => notice.category == NoticeCategory.classes,
    NoticeFilter.general => notice.category == NoticeCategory.general,
  };
}
