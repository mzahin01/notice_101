@Tags(['golden'])
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/theme/app_spacing.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';

import '../helpers/fake_notice_repository.dart';
import '../helpers/pump_app.dart';

/// Pictures of the notice card. If padding, colours, the unread markers or
/// Bangla wrapping change by accident, these fail.
///
/// Tests draw text with a block font, so the images show the layout and
/// colours, not readable words. After an intended change, update them with:
///
///     fvm flutter test --update-goldens test/goldens
void main() {
  setUpAll(initTestLocalization);

  final cards = [
    notice('n1', hour: 17, category: NoticeCategory.exams),
    notice('n2', isRead: true, hour: 11),
    notice(
      'n3',
      hour: 9,
      category: NoticeCategory.classes,
      link: 'https://example.com/a',
    ),
  ];

  Widget scene() => ListView(
    padding: const EdgeInsets.all(AppSpacing.lg),
    children: [
      for (final n in cards) ...[
        NoticeCard(
          notice: n,
          expanded: n.id == 'n3',
          onTap: () {},
          onOpenLink: n.link == null ? null : () {},
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    ],
  );

  Future<void> shoot(
    WidgetTester tester,
    String name, {
    required ThemeData theme,
    Locale locale = en,
  }) async {
    tester.view
      ..physicalSize = const Size(400, 370)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpLocalized(tester, scene(), locale: locale, theme: theme);
    await tester.pump(const Duration(milliseconds: 300)); // card expansion
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  testWidgets('cards, light', (tester) async {
    await shoot(tester, 'cards_light', theme: AppTheme.light);
  });

  testWidgets('cards, dark', (tester) async {
    await shoot(tester, 'cards_dark', theme: AppTheme.dark);
  });

  testWidgets('cards, Bangla', (tester) async {
    await shoot(tester, 'cards_bangla', theme: AppTheme.light, locale: bn);
  });
}
