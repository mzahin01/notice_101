import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:notice_101/main.dart' as app;
import 'package:shared_preferences/shared_preferences.dart';

/// The brief's key flow, on a real device with the real app: the mock API,
/// Dio, the 5-second load and the 0.5-second save all run for real.
///
///     fvm flutter test integration_test
///
/// Open a notice → the save fails (debug switch) → it rolls back to unread
/// with a snackbar → Retry → it is read, and stays read after a reload.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // A tap that misses its target must fail the test, not land elsewhere.
  WidgetController.hitTestWarningShouldBeFatal = true;

  const title = 'Scheduled maintenance tonight'; // n_008, unread in the seed
  const saveFailed = "Couldn't save that. The notice is unread again.";

  /// The "New" label on n_008's card: there while it is unread.
  Finder newLabel() => find.descendant(
    of: find.byKey(const ValueKey('notice-n_008')),
    matching: find.text('New'),
  );

  Finder badge() => find.byKey(const ValueKey('unread-badge'));
  String badgeText(WidgetTester tester) => tester
      .widget<Text>(find.descendant(of: badge(), matching: find.byType(Text)))
      .data!;

  /// Pumps frames until [finder] matches. `pumpAndSettle` would never return
  /// while the skeleton shimmers.
  Future<void> pumpUntil(
    WidgetTester tester,
    Finder finder, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final end = DateTime.now().add(timeout);
    while (finder.evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) {
        fail('Timed out waiting for $finder');
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pumpFor(WidgetTester tester, Duration duration) async {
    final end = DateTime.now().add(duration);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('open → save fails → rollback → Retry saves it', (tester) async {
    // Start from the seed: no read flags or settings from earlier runs.
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    await app.main();
    await tester.pump();

    // Skeletons for the 5-second mock load, then the list.
    await pumpUntil(tester, find.text(title));
    expect(badgeText(tester), '6');
    expect(newLabel(), findsOneWidget);

    // Debug switch: make the next save fail.
    await tester.tap(find.byKey(const ValueKey('notices-menu')));
    await pumpUntil(tester, find.byKey(const ValueKey('menu-debug')));
    await pumpFor(tester, const Duration(milliseconds: 500)); // menu opens
    await tester.tap(find.byKey(const ValueKey('menu-debug')));
    await pumpUntil(tester, find.byKey(const ValueKey('debug-fail-save')));
    await pumpFor(tester, const Duration(milliseconds: 500)); // sheet opens
    await tester.tap(find.byKey(const ValueKey('debug-fail-save')));
    await tester.pump();
    final armed = tester.widget<SwitchListTile>(
      find.byKey(const ValueKey('debug-fail-save')),
    );
    expect(armed.value, isTrue);
    await tester.tapAt(const Offset(20, 40)); // close the sheet
    await pumpFor(tester, const Duration(milliseconds: 600));

    // Open the notice: read at once (optimistic), then rolled back.
    await tester.tap(find.text(title));
    await tester.pump();
    expect(badgeText(tester), '5');
    expect(newLabel(), findsNothing);

    await pumpUntil(tester, find.text(saveFailed));
    expect(badgeText(tester), '6');
    expect(newLabel(), findsOneWidget, reason: 'rolled back to unread');
    await pumpFor(tester, const Duration(milliseconds: 500)); // snackbar in

    // Retry: the switch has turned itself off, so this save succeeds.
    await tester.tap(find.widgetWithText(SnackBarAction, 'Retry'));
    await tester.pump();
    expect(badgeText(tester), '5');
    await pumpFor(tester, const Duration(seconds: 1));
    expect(badgeText(tester), '5');
    expect(newLabel(), findsNothing);
    expect(find.text(saveFailed), findsNothing);

    // The server kept it: a full reload still shows it read.
    await tester.tap(find.byKey(const ValueKey('notices-menu')));
    await pumpUntil(tester, find.byKey(const ValueKey('menu-debug')));
    await pumpFor(tester, const Duration(milliseconds: 500)); // menu opens
    await tester.tap(find.byKey(const ValueKey('menu-debug')));
    await pumpUntil(tester, find.byKey(const ValueKey('debug-reload')));
    await pumpFor(tester, const Duration(milliseconds: 500));
    await tester.tap(find.byKey(const ValueKey('debug-reload')));
    await pumpFor(tester, const Duration(milliseconds: 500));
    await pumpUntil(tester, find.text(title));
    expect(badgeText(tester), '5');
    expect(newLabel(), findsNothing);
  });
}
