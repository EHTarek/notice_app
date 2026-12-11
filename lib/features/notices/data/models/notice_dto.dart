import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

/// Wire format of one notice (snake_case, flat translations).
///
/// Kept separate from the domain [Notice] so a backend rename only touches
/// this file and its mapper, never the widgets.
@freezed
abstract class NoticeDto with _$NoticeDto {
  const NoticeDto._();

  const factory NoticeDto({
    required String id,
    required String category,
    @JsonKey(name: 'title_en') required String titleEn,
    @JsonKey(name: 'title_bn') @Default('') String titleBn,
    @JsonKey(name: 'body_en') required String bodyEn,
    @JsonKey(name: 'body_bn') @Default('') String bodyBn,
    @JsonKey(name: 'published_at') required DateTime publishedAt,
    @JsonKey(name: 'is_read') @Default(false) bool isRead,
    String? link,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);

  Notice toDomain() => Notice(
    id: id,
    // Unknown categories fall back to "general" instead of crashing the list.
    category:
        NoticeCategory.values.asNameMap()[category] ?? NoticeCategory.general,
    title: LocalizedText(en: titleEn, bn: titleBn),
    body: LocalizedText(en: bodyEn, bn: bodyBn),
    publishedAt: publishedAt,
    isRead: isRead,
    link: link == null ? null : Uri.tryParse(link!),
  );
}

/// Wire format of `GET /notices`.
@freezed
abstract class NoticesResponseDto with _$NoticesResponseDto {
  const factory NoticesResponseDto({
    @JsonKey(name: 'server_time') required DateTime serverTime,
    required List<NoticeDto> notices,
  }) = _NoticesResponseDto;

  factory NoticesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseDtoFromJson(json);
}
