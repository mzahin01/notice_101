import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';

import '../../../helpers/fake_notice_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeNoticeRepository repo;

  final seed = [
    notice('A', hour: 12),
    notice('B', hour: 11),
    notice('C', hour: 10),
    notice('D', isRead: true, hour: 9),
  ];

  setUpAll(initTestLocalization);
  setUp(() => repo = FakeNoticeRepository());

  Finder badge() => find.byKey(const ValueKey('unread-badge'));
  String badgeText(WidgetTester tester) => tester
      .widget<Text>(find.descendant(of: badge(), matching: find.byType(Text)))
      .data!;

  Future<void> loadWith(WidgetTester tester, List<dynamic> notices) async {
    repo.fetches.last.complete(notices.cast());
    await pumpFor(tester);
  }

  testWidgets('shows skeletons, then the list', (tester) async {
    await pumpNoticeApp(tester, repo: repo);
    expect(find.byKey(const ValueKey('notice-skeleton')), findsOneWidget);
    expect(find.text('Title A'), findsNothing);

    await loadWith(tester, seed);
    expect(find.byKey(const ValueKey('notice-skeleton')), findsNothing);
    expect(find.text('Title A'), findsOneWidget);
    expect(find.text('New'), findsNWidgets(3));
    expect(badgeText(tester), '3');
  });

  testWidgets('shows the error, and Retry loads the list', (tester) async {
    await pumpNoticeApp(tester, repo: repo);
    repo.fetches.last.completeError(const OfflineFailure());
    await pumpFor(tester);

    expect(find.byKey(const ValueKey('error-view')), findsOneWidget);
    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(
      find.text("You're offline. Check your connection and try again."),
      findsOneWidget,
    );

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byKey(const ValueKey('notice-skeleton')), findsOneWidget);

    await loadWith(tester, seed);
    expect(find.text('Title A'), findsOneWidget);
  });

  testWidgets('shows the empty view when there are no notices', (tester) async {
    await pumpNoticeApp(tester, repo: repo);
    await loadWith(tester, []);
    expect(find.byKey(const ValueKey('empty-view')), findsOneWidget);
    expect(find.text('No notices yet'), findsOneWidget);
  });

  testWidgets('opening a notice expands it and drops the badge by one', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repo: repo);
    await loadWith(tester, seed);

    Text body() => tester.widget<Text>(find.text('Body of A'));
    expect(body().maxLines, 2);

    await tester.tap(find.text('Title A'));
    await pumpFor(tester);
    expect(badgeText(tester), '2');
    expect(body().maxLines, isNull);
    expect(repo.saves.single.id, 'A');
  });

  testWidgets('a failed save shows a snackbar, and Retry saves again', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repo: repo);
    await loadWith(tester, seed);

    await tester.tap(find.text('Title A'));
    await pumpFor(tester);
    repo.saveFor('A').fail(const ServerFailure(500));
    await pumpFor(tester, 1000);

    expect(
      find.text("Couldn't save that. The notice is unread again."),
      findsOneWidget,
    );
    expect(badgeText(tester), '3');
    expect(tester.widget<Text>(find.text('Body of A')).maxLines, isNull);

    await tester.tap(find.widgetWithText(SnackBarAction, 'Retry'));
    await pumpFor(tester);
    expect(repo.saves, hasLength(2));
    expect(badgeText(tester), '2');

    repo.saves.last.succeed();
    await pumpFor(tester);
    expect(badgeText(tester), '2');
  });

  testWidgets('Mark all read clears the badge', (tester) async {
    await pumpNoticeApp(tester, repo: repo);
    await loadWith(tester, seed);

    await tester.tap(find.byKey(const ValueKey('mark-all-read')));
    await pumpFor(tester);
    expect(badge(), findsNothing);
    expect(find.text('New'), findsNothing);
    repo.markAlls.single.complete(3);
    await pumpFor(tester);
    final button = tester.widget<TextButton>(
      find.byKey(const ValueKey('mark-all-read')),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('the Unread filter shows the caught-up view', (tester) async {
    await pumpNoticeApp(tester, repo: repo);
    await loadWith(tester, [notice('X', isRead: true)]);

    await tester.tap(find.byKey(const ValueKey('filter-unread')));
    await pumpFor(tester);
    expect(find.byKey(const ValueKey('caught-up-view')), findsOneWidget);
    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('swiping flips read state, and Undo reverses it after the save', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repo: repo);
    await loadWith(tester, seed);

    await tester.drag(
      find.byKey(const ValueKey('notice-D')),
      const Offset(-500, 0),
    );
    await pumpFor(tester, 1000);
    expect(badgeText(tester), '4');
    expect(find.text('Marked as unread'), findsOneWidget);
    expect(repo.saves.single.isRead, isFalse);

    await tester.tap(find.widgetWithText(SnackBarAction, 'Undo'));
    await pumpFor(tester);
    expect(badgeText(tester), '3');
    expect(repo.saves, hasLength(1), reason: 'undo waits for the first save');

    repo.saves.single.succeed();
    await pumpFor(tester);
    expect(repo.saves, hasLength(2));
    expect(repo.saves.last.isRead, isTrue);
  });

  testWidgets('a swipe over the Retry snackbar brings Retry back after Undo', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repo: repo);
    await loadWith(tester, seed);

    await tester.tap(find.text('Title A'));
    await pumpFor(tester);
    repo.saveFor('A').fail(const ServerFailure(500));
    await pumpFor(tester, 1000);
    expect(find.widgetWithText(SnackBarAction, 'Retry'), findsOneWidget);

    // A swipe on another notice replaces Retry with Undo.
    await tester.drag(
      find.byKey(const ValueKey('notice-D')),
      const Offset(-500, 0),
    );
    await pumpFor(tester, 1000);
    expect(find.widgetWithText(SnackBarAction, 'Undo'), findsOneWidget);
    repo.saveFor('D').succeed();

    // Undo times out after 4 s and slides away; then Retry comes back for A.
    await pumpFor(tester, 7000);
    expect(find.widgetWithText(SnackBarAction, 'Undo'), findsNothing);
    await pumpFor(tester); // let Retry slide in
    expect(find.widgetWithText(SnackBarAction, 'Retry'), findsOneWidget);

    await tester.tap(find.widgetWithText(SnackBarAction, 'Retry'));
    await pumpFor(tester);
    expect(repo.saves.where((s) => s.id == 'A'), hasLength(2));
  });

  testWidgets('an attachment chip shows on an open notice with a link', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repo: repo);
    await loadWith(tester, [
      notice('L', isRead: true, link: 'https://example.com/a'),
    ]);
    final chip = find.byKey(const ValueKey('attachment-L'));
    expect(chip, findsNothing);

    await tester.tap(find.text('Title L'));
    await pumpFor(tester);
    expect(chip, findsOneWidget);
    expect(find.text('Open attachment'), findsOneWidget);
  });

  testWidgets('Bangla fits a 360 px phone at 1.5x text', (tester) async {
    tester.view.physicalSize = const Size(360, 740) * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpNoticeApp(tester, repo: repo, locale: bn);
    await loadWith(tester, seed);
    expect(find.text('নোটিশ'), findsOneWidget);
    expect(badgeText(tester), '৩');

    await tester.tap(find.text('শিরোনাম A'));
    await pumpFor(tester);
    expect(badgeText(tester), '২');
    expect(tester.takeException(), isNull);
  });
}
