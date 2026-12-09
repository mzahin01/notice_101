import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/notices_state.dart';

import '../../../helpers/fake_notice_repository.dart';

void main() {
  late FakeNoticeRepository repo;
  late ProviderContainer container;

  NoticesState read() => container.read(noticesControllerProvider);
  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);
  bool isRead(String id) => read().notices.firstWhere((n) => n.id == id).isRead;

  /// A, B, C unread; D read.
  final seed = [
    notice('A', hour: 12),
    notice('B', hour: 11),
    notice('C', hour: 10),
    notice('D', isRead: true, hour: 9),
  ];

  Future<void> load([List<Notice>? notices]) async {
    read();
    await settle();
    repo.fetches.last.complete(notices ?? seed);
    await settle();
  }

  setUp(() {
    repo = FakeNoticeRepository();
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [noticeRepositoryProvider.overrideWithValue(repo)],
    );
  });

  group('loading', () {
    test('starts loading, then shows notices latest first', () async {
      expect(read().status, LoadStatus.loading);
      await load();
      expect(read().status, LoadStatus.ready);
      expect(read().notices.map((n) => n.id), ['A', 'B', 'C', 'D']);
      expect(read().unreadCount, 3);
    });

    test('a failed first load shows the error, and retry recovers', () async {
      read();
      await settle();
      repo.fetches.last.completeError(const OfflineFailure());
      await settle();
      expect(read().status, LoadStatus.failed);
      expect(read().loadFailure, isA<OfflineFailure>());

      final retry = controller().retry();
      expect(read().status, LoadStatus.loading);
      repo.fetches.last.complete(seed);
      await retry;
      expect(read().status, LoadStatus.ready);
    });

    test('a failed refresh keeps the list and sends one event', () async {
      await load();
      final refresh = controller().refresh();
      expect(read().isRefreshing, isTrue);
      repo.fetches.last.completeError(const ServerFailure(500));
      await refresh;
      expect(read().status, LoadStatus.ready);
      expect(read().notices, hasLength(4));
      expect(read().event, isA<RefreshFailedEvent>());
    });
  });

  group('opening a notice', () {
    test('expands it, marks it read at once and drops the count', () async {
      await load();
      controller().tap('A');
      expect(read().expandedId, 'A');
      expect(isRead('A'), isTrue);
      expect(read().unreadCount, 2);
      expect(repo.saves.single.id, 'A');

      repo.saveFor('A').succeed();
      await settle();
      expect(read().pending, isEmpty);
      expect(read().confirmed.firstWhere((n) => n.id == 'A').isRead, isTrue);
    });

    test('1. independent failures: only the failed one turns unread', () async {
      await load();
      controller().tap('A');
      controller().tap('B');
      repo.saveFor('A').fail(const ServerFailure(500));
      repo.saveFor('B').succeed();
      await settle();

      expect(isRead('A'), isFalse);
      expect(isRead('B'), isTrue);
      expect(
        read().event,
        isA<SaveFailedEvent>().having(
          (e) => e.kind,
          'kind',
          SaveFailureKind.one,
        ),
      );
    });

    test(
      '6. double tap sends one save; tapping an open card sends nothing',
      () async {
        await load();
        controller().tap('A');
        controller().tap('A'); // 7. collapses
        expect(read().expandedId, isNull);
        controller().tap('A'); // opens again, already read
        expect(read().expandedId, 'A');
        expect(repo.saves, hasLength(1));
      },
    );

    test('8. after a rollback the card stays open and looks unread', () async {
      await load();
      controller().tap('A');
      repo.saveFor('A').fail(const ServerFailure(500));
      await settle();
      expect(read().expandedId, 'A');
      expect(isRead('A'), isFalse);
    });

    test(
      '9. in the Unread filter the open card stays until it closes',
      () async {
        await load();
        controller().setFilter(ReadFilter.unread);
        expect(read().visible.map((n) => n.id), ['A', 'B', 'C']);

        controller().tap('A');
        expect(isRead('A'), isTrue);
        expect(read().visible.map((n) => n.id), contains('A'));

        controller().tap('A'); // collapse
        expect(read().visible.map((n) => n.id), ['B', 'C']);
      },
    );

    test('changing the filter closes the open card', () async {
      await load();
      controller().tap('A');
      controller().setFilter(ReadFilter.unread);
      expect(read().expandedId, isNull);
      expect(read().visible.map((n) => n.id), ['B', 'C']);
    });

    test('12. an offline save rolls back the same way', () async {
      await load();
      controller().tap('A');
      repo.saveFor('A').fail(const OfflineFailure());
      await settle();
      expect(isRead('A'), isFalse);
      expect(read().event, isA<SaveFailedEvent>());
    });
  });

  group('mark all read', () {
    test('marks every unread notice read and confirms them', () async {
      await load();
      final done = controller().markAllRead();
      expect(read().unreadCount, 0);
      expect(read().isMarkingAll, isTrue);
      expect(read().canMarkAllRead, isFalse);
      repo.markAlls.single.complete(3);
      await done;
      expect(read().isMarkingAll, isFalse);
      expect(read().confirmed.every((n) => n.isRead), isTrue);
    });

    test('6. it is ignored while one is already running', () async {
      await load();
      unawaited(controller().markAllRead());
      unawaited(controller().markAllRead());
      await settle();
      expect(repo.markAlls, hasLength(1));
    });

    test('2. a failure reverts only the notices it changed', () async {
      await load();
      controller().tap('A');
      repo.saveFor('A').succeed();
      await settle(); // A is now confirmed read

      final done = controller().markAllRead();
      repo.markAlls.single.completeError(const ServerFailure(500));
      await done;

      expect(isRead('A'), isTrue);
      expect(isRead('B'), isFalse);
      expect(isRead('C'), isFalse);
      expect(isRead('D'), isTrue);
      expect(
        read().event,
        isA<SaveFailedEvent>().having(
          (e) => e.kind,
          'kind',
          SaveFailureKind.all,
        ),
      );
    });

    test(
      '3. a single save failing after mark all succeeded stays read',
      () async {
        await load();
        controller().tap('A'); // A's save is in flight
        final all = controller().markAllRead();
        await settle();
        repo.markAlls.single.complete(2);
        await all;

        repo.saveFor('A').fail(const ServerFailure(500));
        await settle();
        expect(isRead('A'), isTrue);
        expect(read().event, isNull, reason: 'nothing was rolled back');
      },
    );
  });

  group('refresh while saving', () {
    test('4. old data arriving mid-save keeps the optimistic change', () async {
      await load();
      controller().tap('A');
      final refresh = controller().refresh();
      repo.fetches.last.complete(seed); // still says A is unread
      await refresh;
      expect(isRead('A'), isTrue);

      repo.saveFor('A').succeed();
      await settle();
      expect(isRead('A'), isTrue);
    });

    test('5. a slow GET started before a save cannot undo it', () async {
      await load();
      final refresh = controller().refresh(); // GET starts
      controller().tap('A');
      repo.saveFor('A').succeed(); // save confirmed while GET is out
      await settle();
      expect(read().pending, isEmpty);

      repo.fetches.last.complete(seed); // stale: A unread
      await refresh;
      expect(isRead('A'), isTrue);
    });

    test('a GET started after a save is trusted', () async {
      await load();
      controller().tap('A');
      repo.saveFor('A').succeed();
      await settle();

      final refresh = controller().refresh();
      repo.fetches.last.complete(seed); // server says A unread again
      await refresh;
      expect(isRead('A'), isFalse);
    });
  });

  group('retry', () {
    test(
      '10. close failures give one combined event; retry resends all',
      () async {
        await load();
        controller().tap('A');
        controller().tap('B');
        repo.saveFor('A').fail(const ServerFailure(500));
        repo.saveFor('B').fail(const ServerFailure(500));
        await settle();

        expect(
          read().event,
          isA<SaveFailedEvent>().having(
            (e) => e.kind,
            'kind',
            SaveFailureKind.many,
          ),
        );
        expect(repo.saves, hasLength(2));

        final retry = controller().retryFailed();
        expect(isRead('A'), isTrue);
        expect(isRead('B'), isTrue);
        expect(repo.saves.map((s) => s.id), ['A', 'B', 'A', 'B']);
        repo.saves[2].succeed();
        repo.saves[3].succeed();
        await retry;
        expect(read().pending, isEmpty);
      },
    );

    test('11. retry skips a notice that has since become read', () async {
      await load();
      controller().tap('A');
      repo.saveFor('A').fail(const ServerFailure(500));
      await settle();

      controller().tap('B'); // closes A, opens B
      controller().tap('A'); // opens A again: a fresh save
      expect(repo.saves.where((s) => s.id == 'A'), hasLength(2));

      await controller().retryFailed();
      expect(repo.saves.where((s) => s.id == 'A'), hasLength(2));
    });

    test('retry after mark all failed sends mark all again', () async {
      await load();
      final first = controller().markAllRead();
      repo.markAlls.single.completeError(const ServerFailure(500));
      await first;

      final retry = controller().retryFailed();
      expect(read().unreadCount, 0);
      expect(repo.markAlls, hasLength(2));
      repo.markAlls.last.complete(3);
      await retry;
      expect(read().confirmed.every((n) => n.isRead), isTrue);
    });

    test('remindFailures sends a new event while failures wait', () async {
      await load();
      controller().tap('A');
      repo.saveFor('A').fail(const ServerFailure(500));
      await settle();
      final first = read().event;

      controller().remindFailures();
      final reminder = read().event;
      expect(reminder, isA<SaveFailedEvent>());
      expect(identical(reminder, first), isFalse, reason: 'a fresh event');

      controller().forgetFailures();
      controller().remindFailures();
      expect(identical(read().event, reminder), isTrue, reason: 'nothing left');
    });
  });

  group('swipe and undo', () {
    test('13. undo while the save is in flight waits, then reverses', () async {
      await load();
      final swipe = controller().setRead('D', isRead: false);
      final undo = controller().setRead('D', isRead: true);
      expect(isRead('D'), isTrue);
      expect(repo.saves, hasLength(1), reason: 'undo waits its turn');

      repo.saveFor('D').succeed(); // server: D unread
      await settle();
      expect(repo.saves, hasLength(2));
      expect(repo.saves.last.isRead, isTrue);

      repo.saves.last.succeed();
      await Future.wait([swipe, undo]);
      expect(isRead('D'), isTrue);
      expect(read().pending, isEmpty);
    });

    test('undo after the first save failed sends nothing more', () async {
      await load();
      final swipe = controller().setRead('D', isRead: false);
      final undo = controller().setRead('D', isRead: true);
      repo.saveFor('D').fail(const ServerFailure(500));
      await Future.wait([swipe, undo]);

      expect(repo.saves, hasLength(1));
      expect(isRead('D'), isTrue);
      expect(read().event, isNull, reason: 'the user already undid it');
    });

    test('a failed mark-as-unread says so', () async {
      await load();
      final swipe = controller().setRead('D', isRead: false);
      expect(isRead('D'), isFalse);
      repo.saveFor('D').fail(const ServerFailure(500));
      await swipe;
      expect(isRead('D'), isTrue);
      expect(
        read().event,
        isA<SaveFailedEvent>().having(
          (e) => e.kind,
          'kind',
          SaveFailureKind.unread,
        ),
      );
    });
  });

  test('category filter combines with the read filter', () async {
    await load([
      notice('A', category: NoticeCategory.exams),
      notice('B', category: NoticeCategory.classes),
      notice('C', category: NoticeCategory.exams, isRead: true),
    ]);
    controller().toggleCategory(NoticeCategory.exams);
    expect(read().visible.map((n) => n.id), ['A', 'C']);
    controller().setFilter(ReadFilter.unread);
    expect(read().visible.map((n) => n.id), ['A']);
    controller().toggleCategory(NoticeCategory.exams); // clears
    expect(read().visible.map((n) => n.id), ['A', 'B']);
  });
}
