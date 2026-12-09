import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/theme_mode.dart';
import 'router.dart';

class NoticeApp extends ConsumerStatefulWidget {
  const NoticeApp({super.key});

  @override
  ConsumerState<NoticeApp> createState() => _NoticeAppState();
}

class _NoticeAppState extends ConsumerState<NoticeApp> {
  late final GoRouter _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => context.tr('app_title'),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeControllerProvider),
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: [
        // easy_localization's own delegate, then Material, Cupertino and widget
        // strings from material_ui (Flutter's built-in ones no longer reach
        // material_ui widgets).
        ...context.localizationDelegates,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: _router,
    );
  }
}
