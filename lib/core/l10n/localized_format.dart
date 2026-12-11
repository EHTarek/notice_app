import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

/// Locale-aware formatting that `tr()` alone doesn't cover.
extension LocalizedFormat on BuildContext {
  /// Formats [value] with the active locale's digits, so the unread badge
  /// reads "৫" in Bangla instead of a Latin "5" inside Bangla text.
  String localizedNumber(num value) =>
      NumberFormat.decimalPattern(locale.toLanguageTag()).format(value);

  /// Short, human relative time in the style of the wireframe:
  /// "Just now", "40 min ago", "2 h ago", "Yesterday", "Mon", "1 Dec".
  ///
  /// Beyond a day we switch to calendar words because "37 h ago" is harder
  /// to scan than "Yesterday".
  String relativeTime(DateTime time, {DateTime? now}) {
    final current = (now ?? DateTime.now()).toLocal();
    final local = time.toLocal();
    final diff = current.difference(local);
    final tag = locale.toLanguageTag();

    if (diff.inMinutes < 1) return tr('time.just_now');
    if (diff.inHours < 1) {
      return tr(
        'time.minutes_ago',
        namedArgs: {'n': localizedNumber(diff.inMinutes)},
      );
    }

    final today = DateUtils.dateOnly(current);
    final day = DateUtils.dateOnly(local);
    final daysAgo = today.difference(day).inDays;

    if (daysAgo == 0) {
      return tr(
        'time.hours_ago',
        namedArgs: {'n': localizedNumber(diff.inHours)},
      );
    }
    if (daysAgo == 1) return tr('time.yesterday');
    if (daysAgo < 7) return DateFormat.E(tag).format(local);
    return DateFormat.MMMd(tag).format(local);
  }
}
