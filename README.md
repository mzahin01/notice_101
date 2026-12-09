# Notice 101

A one-screen school notice board in Flutter. Unread notices stand out, tapping one opens it in place and marks it read at once, and a failed save rolls back with a Retry.

Built with Flutter 3.50.2 (Dart 3.14), Riverpod with code generation, go_router, Dio, freezed and easy_localization. Every screenshot is a real capture from one Pixel 9a emulator (Android 16, release build).

| Notices | Opened in place | Save failed (rollback) |
|---|---|---|
| <img src="docs/screenshots/list.png" width="240"> | <img src="docs/screenshots/opened.png" width="240"> | <img src="docs/screenshots/save_failed.png" width="240"> |

| Loading | Empty | Error (offline) |
|---|---|---|
| <img src="docs/screenshots/loading.png" width="240"> | <img src="docs/screenshots/empty.png" width="240"> | <img src="docs/screenshots/error_offline.png" width="240"> |

| Caught up | Dark | বাংলা |
|---|---|---|
| <img src="docs/screenshots/caught_up.png" width="240"> | <img src="docs/screenshots/dark.png" width="240"> | <img src="docs/screenshots/bangla.png" width="240"> |

**Screen recording (34 s):** [docs/screenshots/demo.mp4](docs/screenshots/demo.mp4). It shows the skeleton, opening notices while the badge counts down, the attachment chip, the debug switch, a failed save rolling back with Retry, Mark all read, the caught-up view and dark mode.

## How to run

The Flutter version is pinned in [`.fvmrc`](.fvmrc).

```sh
fvm install && fvm flutter pub get && fvm flutter run
# without FVM: any Flutter 3.50.x
flutter pub get && flutter run
```

```sh
fvm flutter test                    # 61 unit, widget and golden tests
fvm flutter test integration_test   # full flow on a running emulator or phone
fvm flutter analyze                 # includes riverpod_lint
fvm dart run build_runner build     # only after changing a @freezed / @riverpod / json file
```

Generated `*.g.dart` and `*.freezed.dart` files are committed, so a fresh clone runs without code generation. CI runs the format check, `analyze` and the tests, and checks the golden images on a macOS runner.

## See every state

The mock API answers a GET after **5 s** and a save after **0.5 s**. Nothing fails at random. The **debug switch** (`⋮` → *Debug switch*) is in release builds too. Each toggle works once, then turns itself off.

| State | How |
|---|---|
| Loading | Launch the app, or `⋮` → *Debug switch* → *Reload from scratch*. |
| Empty | In [`mock_notice_api.dart`](lib/features/notices/data/mock_notice_api.dart), comment out the line under `// EMPTY STATE:` and restart. |
| Error | Turn on airplane mode, then *Reload from scratch*. Turn the network back on and tap **Retry**. Or use *Fail next load*. |
| Rollback | Turn on *Fail next save*, then open an unread notice. It goes back to unread with a **Retry** snackbar. Works for *Mark all read* and swipes too. |
| Caught up | *Mark all read*, then the **Unread** chip. |
| Restart | Open a few notices, kill the app and reopen it: they stay read. |

## Key decisions

- **Structure.** One feature, `lib/features/notices/{domain,data,presentation}`, plus `lib/core` for theme, network and shared widgets. `presentation` never imports `data`, and [a test](test/guards/architecture_test.dart) enforces it. [`main.dart`](lib/main.dart) is the only file that sees both: it overrides the abstract `noticeRepositoryProvider` with the Dio implementation.
- **Mock API.** A custom Dio `HttpClientAdapter`, so requests go through Dio's normal path. A connectivity interceptor fails at once when offline. Read flags live in memory and are saved to `shared_preferences` after each successful save. A failed save is never stored.
- **Riverpod.** `NoticesController` is a `keepAlive` notifier with a plain state that carries its own load status. That keeps "refresh failed but the list stays" simple, where `AsyncValue` would fight it. Riverpod's automatic retry is turned off so the error state can show. Snackbars reach the screen as one-time events through `ref.listen`. The debug switch is a notifier too.
- **Optimistic updates: confirmed + pending, not a list snapshot.** The screen shows what the server last confirmed, with the user's pending changes on top, and the badge is computed from that. Each save owns its pending entries. On failure it removes only its own, so the old value shows again and other changes made meanwhile survive. A snapshot restore would wipe them out. Each of these cases has a controller test:
  - only the notices a failed *Mark all read* changed go back to unread
  - a slow refresh can't overwrite a newer save
  - one notice never has two saves in flight
  - several failures share one snackbar
  - Retry skips notices that are already right
  - Retry comes back if another snackbar pushed it aside
- **Unread without colour alone.** A bold title, a dot and a **New** label, plus a tinted card. Screen readers hear read/unread and expanded/collapsed.
- **Theme and text.** Light and dark are built from the four brief colours. Teal text uses a darker shade (`#0B6E86`) for 4.5:1 contrast. All text is in `en.json` / `bn.json`, and [a test](test/guards/translations_test.dart) keeps their keys equal. Bangla uses Bangla digits and day-part times ("বিকাল ৫:৩০").
- **Tests.** Unit and widget tests use a fake repository completed by hand, so no test waits for a real delay. [Golden tests](test/goldens/) cover light, dark and Bangla cards. An [integration test](integration_test/save_failure_flow_test.dart) runs the real app on a device: fail a save, roll back, Retry, then reload to confirm the save was kept.

**Where the brief was unclear**

| Unclear | Chose |
|---|---|
| Mock delay is both 5 s and about 0.5 s | GET 5 s (so the skeleton shows), POST 0.5 s |
| 12 notices asked for, 5 supplied | Kept the 5 (with the Bangla fixed) and added 7: 6 unread, 6 read, two with a link |
| "Turn off the internet" with a mock API | A connectivity check that fails like a real connection error |
| `published_at` is a time with no date | Shown as a time of day, latest first, with no invented dates |
| No endpoint for swipe-to-unread | Added mock `POST /notices/{id}/unread` |
| Filters could refetch | Filter locally, so a chip never costs 5 s |

## What I cut

- **A bundled Bangla font.** The app uses the platform font. Bundling one means shipping its licence too.
- **Real dates and "2 h ago".** The data only has a time of day.
- **An offline cache.** With nothing loaded, the full-screen error shows.
- **The integration test in CI.** It needs a device, so it runs locally.

## With more time

- Cache the last good list for offline cold starts.
- "Time ago" once the API sends dates.
- Bundle a Bangla font, and load it in golden tests so they show real glyphs.
- Run the integration test in CI on an Android emulator.

## AI usage

Every prompt, one by one, with a short summary of how the work went: [AI_PROMPTS.md](AI_PROMPTS.md).

## How I built this

- **Structure:** The theme tokens and the loading, empty and error widgets follow patterns from KheleShikhi, an app I co-founded, used with my co-founder's permission. KheleShikhi uses GetX, so the Riverpod state layer here is new.
- **AI:** I used Claude to study the brief and plan, and Claude Code to write the code.
- **My part:** I set the requirements and reviewed the plan, ran the app on an
  emulator to check every state, and read the controller and tests closely enough
  to explain them.

## My Flutter journey

- **2023:** Pushed my [first Flutter experiment](https://github.com/mzahin01/firstFL).
- **2024:** Learned GetX and Firebase by building a [real-time multiplayer Tic Tac Toe](https://github.com/mzahin01/ToeTicTacMultiPlayer), then took my first contract, MaxLife.
- **2025:** Got into Rive animation and on-device ML Kit, and launched [SuperTrain](https://play.google.com/store/apps/details?id=com.arrijal.tc), a train-ticket finder on Google Play (100+ downloads).
- **2026:** Moved to BLoC and Clean Architecture on [Shorashori](https://shorashori.live), a live-shopping app.
- **Now:** Co-founding [KheleShikhi](https://play.google.com/store/apps/details?id=com.arrijal.kheleshikhi), a learning app on Google Play built with GetX, and using Riverpod for this project.

I learn by shipping. I'm an ECE student at RUET.
