import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

enum NoticeCategory {
  general,
  classes,
  exams;

  /// Unknown or missing categories show as [general] instead of crashing.
  static NoticeCategory parse(String? raw) =>
      NoticeCategory.values.asNameMap()[raw?.trim().toLowerCase()] ?? general;
}

/// One notice, in both languages.
@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,

    /// Time of day it was published. The data has no date, so none is invented.
    required Duration publishedAt,
    required bool isRead,
    String? link,
  }) = _Notice;

  String title(String languageCode) => languageCode == 'bn' ? titleBn : titleEn;

  String body(String languageCode) => languageCode == 'bn' ? bodyBn : bodyEn;
}
