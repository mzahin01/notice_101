import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/notice.dart';
import '../domain/notice_failure.dart';

part 'notices_state.freezed.dart';

enum LoadStatus { loading, ready, failed }

enum ReadFilter { all, unread }

/// A read flag the user asked for that the server hasn't confirmed yet.
/// [op] names the operation that owns it, so a failure only undoes its own.
typedef PendingChange = ({bool isRead, int op});

/// Everything the notices screen shows.
///
/// What the user sees is [confirmed] with [pending] laid on top. The unread
/// count is always derived from that, never stored.
@freezed
abstract class NoticesState with _$NoticesState {
  const NoticesState._();

  const factory NoticesState({
    @Default(LoadStatus.loading) LoadStatus status,
    NoticeFailure? loadFailure,
    @Default(false) bool isRefreshing,

    /// What the server last confirmed.
    @Default(<Notice>[]) List<Notice> confirmed,

    /// Optimistic changes still in flight, by notice id.
    @Default(<String, PendingChange>{}) Map<String, PendingChange> pending,
    @Default(false) bool isMarkingAll,
    @Default(ReadFilter.all) ReadFilter filter,
    NoticeCategory? category,
    String? expandedId,

    /// The latest one-time event for the screen (snackbars).
    NoticeEvent? event,
  }) = _NoticesState;

  bool isRead(Notice notice) => pending[notice.id]?.isRead ?? notice.isRead;

  /// Confirmed + pending, latest first.
  List<Notice> get notices {
    final merged = [
      for (final n in confirmed)
        pending.containsKey(n.id) ? n.copyWith(isRead: isRead(n)) : n,
    ];
    merged.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return merged;
  }

  int get unreadCount => notices.where((n) => !n.isRead).length;

  /// What the list shows under the current filters. In the Unread filter the
  /// open card stays visible even though opening it marked it read.
  List<Notice> get visible => [
    for (final n in notices)
      if ((category == null || n.category == category) &&
          (filter == ReadFilter.all || !n.isRead || n.id == expandedId))
        n,
  ];

  bool get canMarkAllRead =>
      status == LoadStatus.ready && !isMarkingAll && unreadCount > 0;

  bool isSaving(String id) => pending.containsKey(id);
}

/// One-time messages from the controller to the screen. [serial] makes every
/// event distinct, so the same kind twice in a row still fires twice.
sealed class NoticeEvent {
  const NoticeEvent(this.serial);

  final int serial;
}

/// A save failed and was rolled back.
final class SaveFailedEvent extends NoticeEvent {
  const SaveFailedEvent(super.serial, this.kind);

  final SaveFailureKind kind;
}

enum SaveFailureKind {
  /// One mark-as-read failed.
  one,

  /// One mark-as-unread failed.
  unread,

  /// Mark all read failed.
  all,

  /// Several things failed close together.
  many,
}

/// A pull-to-refresh failed. The list stays on screen.
final class RefreshFailedEvent extends NoticeEvent {
  const RefreshFailedEvent(super.serial, this.failure);

  final NoticeFailure failure;
}
