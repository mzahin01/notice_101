import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/formats.dart';
import '../domain/notice.dart';
import '../domain/notice_failure.dart';
import 'notices_state.dart';

/// Turns domain values into words and icons. Raw errors never reach the user:
/// every failure maps to a translation key.
extension NoticeLabels on BuildContext {
  String get languageCode => locale.languageCode;

  String noticeTime(Duration publishedAt) =>
      formatTimeOfDay(publishedAt, languageCode, (key) => tr(key));

  String number(int value) => localizeNumber(value, languageCode);

  String categoryName(NoticeCategory category) =>
      tr('category.${category.name}');

  String loadFailureText(NoticeFailure failure) => tr(switch (failure) {
    OfflineFailure() => 'error.offline',
    ServerFailure() => 'error.server',
    UnexpectedFailure() => 'error.unexpected',
  });

  String refreshFailureText(NoticeFailure failure) => tr(switch (failure) {
    OfflineFailure() => 'error.refresh_offline',
    _ => 'error.refresh_failed',
  });

  String saveFailureText(SaveFailureKind kind) => tr(switch (kind) {
    SaveFailureKind.one => 'save.failed_one',
    SaveFailureKind.unread => 'save.failed_unread',
    SaveFailureKind.all => 'save.failed_all',
    SaveFailureKind.many => 'save.failed_many',
  });
}

IconData categoryIcon(NoticeCategory category) => switch (category) {
  NoticeCategory.classes => Icons.videocam_rounded,
  NoticeCategory.exams => Icons.campaign_rounded,
  NoticeCategory.general => Icons.description_rounded,
};
