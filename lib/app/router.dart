import 'package:go_router/go_router.dart';

import '../features/notices/presentation/notices_screen.dart';

/// One route. A notice opens in place, so there is no detail page.
GoRouter createRouter() => GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const NoticesScreen()),
  ],
);
