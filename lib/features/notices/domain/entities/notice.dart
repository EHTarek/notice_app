import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

/// What a notice is about. Drives the icon, the label and the category chips.
enum NoticeCategory { exams, classes, general }

/// A piece of text that exists in both app languages.
///
/// Notices arrive with both translations, so switching language is instant
/// and needs no refetch.
@freezed
abstract class LocalizedText with _$LocalizedText {
  const LocalizedText._();

  const factory LocalizedText({required String en, required String bn}) =
      _LocalizedText;

  /// Falls back to English if a Bangla translation is missing.
  String resolve(String languageCode) =>
      languageCode == 'bn' && bn.trim().isNotEmpty ? bn : en;
}

/// A single school notice, as the rest of the app sees it.
@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required NoticeCategory category,
    required LocalizedText title,
    required LocalizedText body,
    required DateTime publishedAt,
    required bool isRead,

    /// Optional link to a file or page (shown as an attachment chip).
    Uri? link,
  }) = _Notice;
}
