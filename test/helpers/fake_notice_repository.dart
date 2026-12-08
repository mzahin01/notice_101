import 'dart:async';

import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';

/// A [NoticeRepository] where the test decides when, and how, every call
/// finishes. Nothing waits for a real delay.
class FakeNoticeRepository implements NoticeRepository {
  final fetches = <Completer<List<Notice>>>[];
  final saves = <SaveCall>[];
  final markAlls = <Completer<int>>[];

  @override
  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) {
    final call = Completer<List<Notice>>();
    fetches.add(call);
    return call.future;
  }

  @override
  Future<void> markRead(String id) => _save(id, true);

  @override
  Future<void> markUnread(String id) => _save(id, false);

  Future<void> _save(String id, bool isRead) {
    final call = SaveCall(id, isRead);
    saves.add(call);
    return call.completer.future;
  }

  @override
  Future<int> markAllRead() {
    final call = Completer<int>();
    markAlls.add(call);
    return call.future;
  }

  SaveCall saveFor(String id) => saves.lastWhere((s) => s.id == id);
}

class SaveCall {
  SaveCall(this.id, this.isRead);

  final String id;
  final bool isRead;
  final completer = Completer<void>();

  void succeed() => completer.complete();
  void fail(Object failure) => completer.completeError(failure);
}

Notice notice(
  String id, {
  bool isRead = false,
  int hour = 9,
  NoticeCategory category = NoticeCategory.general,
  String? link,
}) => Notice(
  id: id,
  category: category,
  titleEn: 'Title $id',
  titleBn: 'শিরোনাম $id',
  bodyEn: 'Body of $id',
  bodyBn: 'বিবরণ $id',
  publishedAt: Duration(hours: hour),
  isRead: isRead,
  link: link,
);

/// Lets queued microtasks and future callbacks run.
Future<void> settle() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}
