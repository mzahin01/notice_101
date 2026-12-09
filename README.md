# Notice 101

A one-screen school notice board in Flutter: unread notices stand out, tapping one opens it in place and marks it read at once, and a failed save rolls back kindly with Retry.

All screenshots are real captures from one Android emulator (Pixel 9a, Android 16, release build).

| Notices | Opened in place | Save failed (rollback) |
|---|---|---|
| <img src="docs/screenshots/list.png" width="240"> | <img src="docs/screenshots/opened.png" width="240"> | <img src="docs/screenshots/save_failed.png" width="240"> |

| Loading | Empty | Error (offline) |
|---|---|---|
| <img src="docs/screenshots/loading.png" width="240"> | <img src="docs/screenshots/empty.png" width="240"> | <img src="docs/screenshots/error_offline.png" width="240"> |

| Caught up | Dark | বাংলা |
|---|---|---|
| <img src="docs/screenshots/caught_up.png" width="240"> | <img src="docs/screenshots/dark.png" width="240"> | <img src="docs/screenshots/bangla.png" width="240"> |

**Recording (34 s):** [docs/screenshots/demo.mp4](docs/screenshots/demo.mp4). It shows the skeleton, opening a notice, the badge counting down, the debug switch, a failed save rolling back with Retry, and Mark all read.

## How to run

The Flutter version is pinned in [`.fvmrc`](.fvmrc) (3.44.0, Dart 3.12).

```sh
# With FVM
fvm install
fvm flutter pub get
fvm flutter run

# Without FVM (any Flutter 3.44.x)
flutter pub get
flutter run
```

Tests, checks and code generation:

```sh
fvm flutter test                      # 61 unit, widget and golden tests, no device needed
fvm flutter test integration_test     # the full flow on a running emulator or phone
fvm flutter analyze
fvm dart format --output=none --set-exit-if-changed .
fvm dart run build_runner build   # only after changing a @freezed / @riverpod / json file
```

Generated `*.g.dart` and `*.freezed.dart` files are committed, so a fresh clone runs without code generation. After an intended UI change, refresh the golden images with `fvm flutter test --update-goldens test/goldens`. CI ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)) runs the format check, analyze and the tests on the `.fvmrc` version, with the golden images checked in a separate macOS job.

## See every state

The mock API answers a GET after **5 seconds** and a save after **0.5 seconds**. Nothing fails at random. The **debug switch** (top-right `⋮` menu → *Debug switch*) is in release builds too, so reviewers can use it. Each toggle works once, then turns itself off.

| State | How to see it |
|---|---|
| **Loading** | Launch the app: skeleton cards for 5 s. Or `⋮` → *Debug switch* → *Reload from scratch*. |
| **Empty** | In [`mock_notice_api.dart`](lib/features/notices/data/mock_notice_api.dart), comment out the line under `// EMPTY STATE:` and restart. It still compiles and analyzes cleanly. |
| **Error** | Turn on airplane mode (or Wi-Fi and mobile data off), then relaunch or use *Reload from scratch*. Turn the network back on and tap **Retry**. Alternatively, turn on *Fail next load* and use *Reload from scratch*. |
| **Refresh failed** | With the list showing, turn on *Fail next load* (or go offline) and pull to refresh. The list stays and a snackbar offers Retry. |
| **Rollback** | Turn on *Fail next save*, then open an unread notice. It turns read, then back to unread after 0.5 s with a snackbar and **Retry**. The same works for *Mark all read* and for swipes. |
| **Caught up** | Tap *Mark all read* (or open every unread notice), then the **Unread** chip. |
| **Restart** | Open a few notices, close the app fully and reopen it: they are still read. A failed save is never stored. |
| **Language / theme** | `⋮` → English / বাংলা and System / Light / Dark. Both are remembered. |

## Key decisions

**Structure.** One feature, `lib/features/notices/{domain,data,presentation}`, plus `lib/core` for theme, network, localization helpers and shared widgets.

- `domain` holds the `Notice` model (freezed), a sealed `NoticeFailure` (`offline`, `server`, `unexpected`) and the abstract `NoticeRepository`. Its provider throws until overridden.
- `data` holds the DTO, the mock API (a custom Dio `HttpClientAdapter`), the read-state store and `DioNoticeRepository`, which turns every `DioException` into a `NoticeFailure`.
- `presentation` holds the controller, its state, the screen and widgets. It only imports `domain`. [`architecture_test.dart`](test/guards/architecture_test.dart) fails if any file in `presentation/` imports `data/`.
- [`main.dart`](lib/main.dart) is the only place that sees both sides. It builds Dio and the mock API and overrides `noticeRepositoryProvider` with the real implementation.

**Riverpod.** `riverpod_annotation` codegen throughout. `NoticesController` is a `@Riverpod(keepAlive: true)` notifier with a plain (non-async) state that carries its own `LoadStatus`. That keeps "refresh failed but the list stays" and "pending saves survive a refresh" simple. With `AsyncValue` they would fight its loading and error semantics. Riverpod 3 retries failed providers by default, which would hide the error state, so `retry` is turned off in `ProviderScope` and in test containers. The controller never touches `BuildContext`. Snackbar messages reach the screen as one-time events, which it reads with `ref.listen`. Each event has a serial number, so the same kind of event twice in a row still fires twice. The debug switch is a notifier too, with an immutable `(failNextLoad, failNextSave)` record as its state. The mock API only sees a small `FaultSource` interface, so the data layer doesn't depend on Riverpod.

**Optimistic updates: confirmed + pending, not a list snapshot.** The controller keeps:

- `confirmed`: what the server last confirmed;
- `pending`: notice id → the read value the user wants, plus the id of the operation that owns it.

The screen shows *confirmed + pending*. The unread badge is computed from that and never stored. Starting a save adds pending entries. Success writes them into `confirmed` and removes them. Failure removes **only that operation's** entries, so the old value shows again by itself. Restoring a saved copy of the whole list would wipe out other changes made in the meantime: if A fails while B succeeds, a snapshot taken before A would also undo B. With ownership, each failure undoes exactly its own change. The rest follows from that:

- *Mark all read fails*: only the notices it changed go back to unread.
- *A single save fails after Mark all succeeded*: the notice stays read, because `confirmed` already says read. No snackbar, because nothing visibly rolled back.
- *Refresh during a save*: pending entries sit on top of whatever the GET returns.
- *Slow refresh*: each confirmed change gets a tick from a counter. A GET remembers the tick it started at and ignores flags for notices confirmed after that.
- *Double taps*: a second save for the same notice waits for the first one (one in flight per notice). Tapping an open card only closes it. Mark all read is disabled while it runs.
- *Several failures close together*: one snackbar, not a queue. Retry retries everything that failed, and skips any notice that already has the wanted value.
- *Another snackbar replaces Retry* (a swipe's Undo, a failed refresh): the failures are kept, and when that snackbar closes the Retry snackbar comes back. A failure is never left without a way to retry.
- *Undo of a swipe while its save is in flight*: waits for that save, then sends the reverse, or nothing if the first save failed.
- In the **Unread** filter, the open card stays visible after being marked read, until it is closed or the filter changes.

Each of these has a test in [`notices_controller_test.dart`](test/features/notices/presentation/notices_controller_test.dart), driven by a fake repository whose calls are completed by hand (`Completer`s). No test waits for a real delay.

**Tests at three levels.**

- *Unit and widget* (`test/`): the controller rules above, the mock API and DTO, time formatting, the screen's states and snackbars. Guard tests check the layer rule and that `en.json` and `bn.json` match.
- *Golden* ([`test/goldens/`](test/goldens/)): unread, read and opened cards in light, dark and Bangla. Tests draw text in Flutter's block test font, so the images catch layout, colour and wrapping changes, not wording. Text renders slightly differently on Linux, so the images are made on macOS and CI checks them on a macOS runner, with a 0.5% pixel tolerance for anti-aliasing.
- *Integration* ([`integration_test/`](integration_test/save_failure_flow_test.dart)): the real app on a device, with the real 5 s load and 0.5 s save. It arms *Fail next save*, opens an unread notice, checks the rollback and snackbar, taps Retry, then reloads to confirm the save was kept. A tap that misses its target fails the test. It passed on the Pixel 9a emulator (Android 16). CI doesn't run it, because CI has no device.

**Errors never reach the user raw.** Each `NoticeFailure` maps to a translation key in the presentation layer. Offline has its own wording.

**Theme.** Light and dark are both built from the four brief colours. White on `#0891B2` is only 3.7:1, so teal *text* and filled buttons use a darker shade (`#0B6E86`, 5.3:1 on `#E6F6FA`). `#0891B2` stays for dots, borders and icons. Quiet text is `#5B6E77` (5:1). Colours live in a `ThemeExtension` (`AppColors`) next to Material's `ColorScheme`, and spacing and radius are tokens. No feature widget has a `Color(0x…)` or a bare spacing number.

**Unread without colour alone.** An unread notice has a bold title, a dot and a **New** label, plus a tinted background and border. Screen readers hear the title, read or unread, and expanded or collapsed. Swipe-to-toggle is also offered as a custom accessibility action.

**Localization.** `easy_localization` with `assets/translations/en.json` and `bn.json`. [`translations_test.dart`](test/guards/translations_test.dart) checks that both have the same keys and that every key used in `lib/` exists. Times read "5:30 PM" in English and "বিকাল ৫:৩০" in Bangla, with day-part words from `bn.json` (ভোর 4–6, সকাল 6–12, দুপুর 12–15, বিকাল 15–18, সন্ধ্যা 18–20, রাত otherwise). The badge and times use Bangla digits.

**Brief ambiguities, and what I chose:**

| Unclear in the brief | Decision |
|---|---|
| The mock delay is given as both 5 s and about 0.5 s | GET takes 5 s, so the skeleton can be checked. POST takes 0.5 s. Both are named constants (`kMockGetDelay`, `kMockPostDelay`) and injectable, so tests use zero. |
| Asks for 12 notices, supplies 5 | Used the 5 supplied (with the Bangla text fixed) and added 7 more: 6 unread and 6 read, two with a link. |
| "Turn off the internet", but a mock API needs no internet | A Dio interceptor checks `connectivity_plus` first and fails like a real connection error, at once, without waiting 5 s. |
| `published_at` is a time with no date | Treated as a time of day. No dates are invented. Latest time first. |
| Swipe-to-unread has no endpoint | Added a mock `POST /notices/{id}/unread`, documented as an extension. |
| Switching filters could refetch | Filters work locally on one source of truth, so a chip never costs 5 seconds. The mock API still supports `?filter=unread`, with a test. |
| Wireframe shows category chips beside All / Unread | All / Unread on the first row, category chips (bonus) on a second, horizontally scrolling row, so the two groups read as separate filters. |
| Wireframe's collapsed card shows no body | Collapsed cards show a two-line preview of the body; opening shows the full text. |
| Mark all read on a narrow phone with large text | It becomes an icon button with a tooltip when the screen is under 400 px wide and text is scaled above 1.2×, so nothing overflows. |

**Versions.** Packages were added with `flutter pub add`. `freezed` is on the pre-release `4.0.0-dev.3`, the only version that resolves here. The stable 3.x line can't share an analyzer version with `riverpod_generator` 4.0.10, and stable 4.0.3 needs Dart 3.13, while the pinned Flutter 3.44.0 ships Dart 3.12. Moving to a stable freezed therefore means a Flutter upgrade, which I left for later. Its API matches freezed 3 (`abstract`/`sealed` classes). `riverpod_lint` was left out because it doesn't resolve alongside the current Riverpod. Newer `build_runner` ignores `--delete-conflicting-outputs`, so plain `build` is enough. Flutter stays on 3.44.0, as pinned.

## What I cut

- **Bundled Bangla font.** The app uses the platform font (Noto Sans Bengali on Android). Bundling one would mean shipping its OFL licence too.
- **Real dates.** The data only has a time of day, so the card shows "5:30 PM", not "2 h ago" as in the wireframe.
- **Offline cache of the list.** Notices are fetched on launch, and the full-screen error appears when there is nothing to show.
- **Integration tests in CI.** The device test runs locally on an emulator. CI runs everything else.

## With more time

- Cache the last good list so a cold start offline still shows something.
- A real "time ago" with dates once the API sends them.
- Bundle a Bangla font for consistent rendering across devices, and load it in golden tests so they show real glyphs.
- Run the integration test in CI on an Android emulator.
- Upgrade Flutter so `freezed` can move to a stable 4.x release.

## How I built this

- **Structure:** The theme tokens and the loading, empty and error widgets follow
  patterns from KheleShikhi, an app I co-founded, used with my co-founder's
  permission. KheleShikhi uses GetX, so the Riverpod state layer here is new.
- **AI:** I used Claude to study the brief and plan, and Claude Code to write the
  code. Every prompt is in [AI_PROMPTS.md](AI_PROMPTS.md).
- **My part:** TODO(Zahin): what I reviewed, changed and tested myself.

## My Flutter journey

- **2023:** Pushed my [first Flutter experiment](https://github.com/mzahin01/firstFL).
- **2024:** Learned GetX and Firebase by building a
  [real-time multiplayer Tic Tac Toe](https://github.com/mzahin01/ToeTicTacMultiPlayer),
  then took my first contract, MaxLife.
- **2025:** Got into Rive animation and on-device ML Kit, and launched
  [SuperTrain](https://play.google.com/store/apps/details?id=com.arrijal.tc),
  a train-ticket finder on Google Play (100+ downloads).
- **2026:** Moved to BLoC and Clean Architecture on
  [Shorashori](https://shorashori.live), a live-shopping app.
- **Now:** Co-founding
  [KheleShikhi](https://play.google.com/store/apps/details?id=com.arrijal.kheleshikhi),
  a learning app on Google Play built with GetX, and using Riverpod for this project.

I learn by shipping. I'm an ECE student at RUET.
