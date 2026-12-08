import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'notice.dart';

part 'notice_repository.g.dart';

/// What the app needs from a notice backend. Every method throws a
/// `NoticeFailure` when it fails.
abstract interface class NoticeRepository {
  Future<List<Notice>> fetchNotices({bool unreadOnly = false});

  Future<void> markRead(String id);

  /// An extension to the brief's API, used by swipe-to-unread.
  Future<void> markUnread(String id);

  /// Returns how many notices changed.
  Future<int> markAllRead();
}

/// Declared against the interface so the presentation layer never sees the
/// data layer. `main.dart` overrides it with the real implementation.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) =>
    throw UnimplementedError('Override noticeRepositoryProvider in main.dart');
