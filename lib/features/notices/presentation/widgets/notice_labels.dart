import 'package:flutter/material.dart';

import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_filter.dart';

/// Icon and translation key for each category, kept next to each other so
/// adding a category is a one-file change in the UI.
extension NoticeCategoryLabels on NoticeCategory {
  String get labelKey => 'category.$name';

  IconData get icon => switch (this) {
    NoticeCategory.exams => Icons.campaign_outlined,
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.general => Icons.description_outlined,
  };
}

extension NoticeFilterLabels on NoticeFilter {
  String get labelKey => 'filters.$name';
}
