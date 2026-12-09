import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/debug/fault_switch.dart';
import 'package:notice_101/core/network/dio_client.dart';
import 'package:notice_101/features/notices/data/dio_notice_repository.dart';
import 'package:notice_101/features/notices/data/mock_notice_api.dart';
import 'package:notice_101/features/notices/data/read_state_store.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late ProviderContainer container;
  late FaultSwitch faults;
  var online = true;

  final seed = File('assets/mock/notices.json').readAsStringSync();

  ({MockNoticeApi api, DioNoticeRepository repo, Dio dio}) build() {
    final api = MockNoticeApi(
      loadSeed: () async => seed,
      store: ReadStateStore(prefs),
      faults: faults,
      getDelay: Duration.zero,
      postDelay: Duration.zero,
    );
    final dio = createDio(adapter: api, isOnline: () async => online);
    return (api: api, repo: DioNoticeRepository(dio), dio: dio);
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    container = ProviderContainer();
    addTearDown(container.dispose);
    faults = container.read(faultSwitchProvider.notifier);
    online = true;
  });

  test('GET /notices returns all 12 with server_time', () async {
    final (:api, :repo, :dio) = build();
    final response = await dio.get<Map<String, dynamic>>('/notices');
    expect(response.statusCode, 200);
    expect(response.data!['server_time'], isA<String>());
    expect(await repo.fetchNotices(), hasLength(12));
  });

  test('GET /notices?filter=unread returns only unread', () async {
    final (:api, :repo, :dio) = build();
    final unread = await repo.fetchNotices(unreadOnly: true);
    expect(unread, hasLength(6));
    expect(unread.every((n) => !n.isRead), isTrue);
  });

  test('a successful read shows in the next GET', () async {
    final (:api, :repo, :dio) = build();
    final response = await dio.post<Map<String, dynamic>>(
      '/notices/n_001/read',
    );
    expect(response.data, {'id': 'n_001', 'is_read': true});
    final notices = await repo.fetchNotices();
    expect(notices.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
  });

  test('mark as unread is supported as an extension', () async {
    final (:api, :repo, :dio) = build();
    await repo.markUnread('n_002');
    final notices = await repo.fetchNotices();
    expect(notices.firstWhere((n) => n.id == 'n_002').isRead, isFalse);
  });

  test('read-all reports how many changed', () async {
    final (:api, :repo, :dio) = build();
    expect(await repo.markAllRead(), 6);
    expect(await repo.fetchNotices(unreadOnly: true), isEmpty);
    expect(await repo.markAllRead(), 0);
  });

  test('read flags survive rebuilding the API from storage', () async {
    await build().repo.markRead('n_001');
    await build().repo.markUnread('n_002');

    final notices = await build().repo.fetchNotices();
    expect(notices.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
    expect(notices.firstWhere((n) => n.id == 'n_002').isRead, isFalse);
  });

  test('a failed save is neither applied nor stored', () async {
    final (:api, :repo, :dio) = build();
    faults.setFailNextSave(true);
    await expectLater(
      repo.markRead('n_001'),
      throwsA(isA<ServerFailure>().having((f) => f.statusCode, 'status', 500)),
    );
    expect(prefs.getString('notice_read_flags'), isNull);

    final again = await build().repo.fetchNotices();
    expect(again.firstWhere((n) => n.id == 'n_001').isRead, isFalse);
    final same = await repo.fetchNotices();
    expect(same.firstWhere((n) => n.id == 'n_001').isRead, isFalse);
  });

  test('a debug load failure happens exactly once', () async {
    final (:api, :repo, :dio) = build();
    faults.setFailNextLoad(true);
    await expectLater(repo.fetchNotices(), throwsA(isA<ServerFailure>()));
    expect(
      container.read(faultSwitchProvider).failNextLoad,
      isFalse,
      reason: 'it turns itself off',
    );
    expect(await repo.fetchNotices(), hasLength(12));
  });

  test('a debug save failure happens exactly once', () async {
    final (:api, :repo, :dio) = build();
    faults.setFailNextSave(true);
    await expectLater(repo.markAllRead(), throwsA(isA<ServerFailure>()));
    expect(container.read(faultSwitchProvider).failNextSave, isFalse);
    expect(await repo.markAllRead(), 6);
  });

  test('offline requests fail fast as OfflineFailure', () async {
    final api = MockNoticeApi(
      loadSeed: () async => seed,
      store: ReadStateStore(prefs),
      faults: faults,
      getDelay: const Duration(hours: 1), // would hang if it got this far
    );
    final repo = DioNoticeRepository(
      createDio(adapter: api, isOnline: () async => false),
    );
    await expectLater(repo.fetchNotices(), throwsA(isA<OfflineFailure>()));
    await expectLater(repo.markRead('n_001'), throwsA(isA<OfflineFailure>()));
  });

  test('a broken saved value is ignored', () async {
    SharedPreferences.setMockInitialValues({'notice_read_flags': 'not json'});
    prefs = await SharedPreferences.getInstance();
    expect(await build().repo.fetchNotices(), hasLength(12));
  });
}
