import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/core/storage/preferences.dart';
import 'package:notice_101/features/notices/domain/notice_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

const en = Locale('en');
const bn = Locale('bn');

/// Serves the real translation files from memory, so loading them needs no
/// asset bundle round trip inside the fake-async test zone.
class _FileAssetLoader extends AssetLoader {
  const _FileAssetLoader();

  static final _cache = <String, Map<String, dynamic>>{};

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    final lang = locale.languageCode;
    return _cache[lang] ??= jsonDecode(
      File('assets/translations/$lang.json').readAsStringSync(),
    ) as Map<String, dynamic>;
  }
}

/// Call once from `setUpAll`.
Future<void> initTestLocalization() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  EasyLocalization.logger.enableBuildModes = [];
  await EasyLocalization.ensureInitialized();
}

/// Pumps the whole app with [repo] in place of the real backend.
Future<void> pumpNoticeApp(
  WidgetTester tester, {
  required NoticeRepository repo,
  Locale locale = en,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        noticeRepositoryProvider.overrideWithValue(repo),
      ],
      child: EasyLocalization(
        supportedLocales: const [en, bn],
        path: 'assets/translations',
        assetLoader: const _FileAssetLoader(),
        startLocale: locale,
        fallbackLocale: en,
        saveLocale: false,
        child: const NoticeApp(),
      ),
    ),
  );
  // Let translations load and the first frame build.
  await tester.pump();
  await tester.pump();
}

/// Advances the clock without waiting for endless animations to settle.
Future<void> pumpFor(WidgetTester tester, [int ms = 500]) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(Duration(milliseconds: ms ~/ 5));
  }
}

/// Pumps [child] alone in a localized, themed [MaterialApp], for widget and
/// golden tests that don't need the whole app.
Future<void> pumpLocalized(
  WidgetTester tester,
  Widget child, {
  Locale locale = en,
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [en, bn],
      path: 'assets/translations',
      assetLoader: const _FileAssetLoader(),
      startLocale: locale,
      fallbackLocale: en,
      saveLocale: false,
      child: Builder(
        builder: (context) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: [
            ...context.localizationDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: Scaffold(body: child),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}
