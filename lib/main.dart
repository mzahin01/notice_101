import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/debug/fault_switch.dart';
import 'core/network/connectivity_interceptor.dart';
import 'core/network/dio_client.dart';
import 'core/storage/preferences.dart';
import 'features/notices/data/dio_notice_repository.dart';
import 'features/notices/data/mock_notice_api.dart';
import 'features/notices/data/read_state_store.dart';
import 'features/notices/domain/notice_repository.dart';

/// The only place that sees both the data layer and the presentation layer.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: ProviderScope(
        // Riverpod 3 retries failed providers by default, which would hide
        // the error state behind endless loading.
        retry: (_, _) => null,
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          // The mock API reads the debug switch, which lives in Riverpod,
          // so it is built here from the provider's ref.
          noticeRepositoryProvider.overrideWith((ref) {
            final api = MockNoticeApi(
              loadSeed: () => rootBundle.loadString('assets/mock/notices.json'),
              store: ReadStateStore(prefs),
              faults: ref.watch(faultSwitchProvider.notifier),
            );
            final dio = createDio(adapter: api, isOnline: deviceIsOnline);
            return DioNoticeRepository(dio);
          }),
        ],
        child: const NoticeApp(),
      ),
    ),
  );
}
