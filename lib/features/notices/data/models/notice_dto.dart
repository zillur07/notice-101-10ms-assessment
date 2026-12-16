import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

@freezed
abstract class NoticeDto with _$NoticeDto {
  const NoticeDto._();

  const factory NoticeDto({
    required String id,
    @Default('general') String category,
    @JsonKey(name: 'title_en') @Default('') String titleEn,
    @JsonKey(name: 'title_bn') @Default('') String titleBn,
    @JsonKey(name: 'body_en') @Default('') String bodyEn,
    @JsonKey(name: 'body_bn') @Default('') String bodyBn,
    @JsonKey(name: 'published_at') @Default('') String publishedAt,
    @JsonKey(name: 'is_read') @Default(false) bool isRead,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);

  Notice toDomain({bool forceRead = false}) {
    return Notice(
      id: id,
      category: _mapCategory(category),
      titleEn: titleEn,
      titleBn: titleBn,
      bodyEn: bodyEn,
      bodyBn: bodyBn,
      publishedAt: publishedAt,
      isRead: isRead || forceRead,
    );
  }

  static NoticeCategory _mapCategory(String value) {
    switch (value.toLowerCase()) {
      case 'classes':
        return NoticeCategory.classes;
      case 'exams':
        return NoticeCategory.exams;
      default:
        return NoticeCategory.general;
    }
  }
}