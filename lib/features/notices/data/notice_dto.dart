import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/notice.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

/// A notice exactly as the API sends it (snake_case JSON).
@freezed
abstract class NoticeDto with _$NoticeDto {
  const NoticeDto._();

  const factory NoticeDto({
    required String id,
    String? category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,

    /// "HH:mm:ss", a time of day with no date.
    required String publishedAt,
    required bool isRead,
    String? link,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);

  Notice toDomain() => Notice(
    id: id,
    category: NoticeCategory.parse(category),
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: parseTimeOfDay(publishedAt),
    isRead: isRead,
    link: (link?.trim().isEmpty ?? true) ? null : link!.trim(),
  );
}

/// "16:00:01" → 16 h 0 min 1 s since midnight. Throws [FormatException].
Duration parseTimeOfDay(String raw) {
  final match = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2}))?$').firstMatch(raw);
  if (match == null) throw FormatException('Bad time of day', raw);
  final hours = int.parse(match[1]!);
  final minutes = int.parse(match[2]!);
  final seconds = int.parse(match[3] ?? '0');
  if (hours > 23 || minutes > 59 || seconds > 59) {
    throw FormatException('Bad time of day', raw);
  }
  return Duration(hours: hours, minutes: minutes, seconds: seconds);
}
