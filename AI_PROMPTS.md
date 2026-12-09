# AI usage log

The brief asks for every prompt, one by one. They're all below, word for word, after a short summary of how the work went. Long pasted texts are folded; click to open them.

## Summary

| Stage | Tool | Prompts | What happened |
|---|---|---|---|
| Plan | Claude chat | 1–5 | Read the brief, chose the stack, and listed what a strong submission needs (FVM, light/dark, Dio, localization). Claude then wrote one detailed build prompt, based on the brief and the patterns in my KheleShikhi app. |
| Build | Claude Code | 6–7 | Claude Code worked through that prompt in phases: setup, data layer, list, optimistic updates, polish, bonus features, checks, docs. It committed after each phase and captured real screenshots on an emulator. |
| Publish | Claude Code | 8 | Connected the GitHub repository and pushed. |
| Improve | Claude Code | 9–10 | Explained the remaining ideas for someone coming from GetX. Then made the debug switch a Riverpod notifier, fixed a lost Retry snackbar, and added golden tests and an integration test that runs on a device. |
| Migrate | Claude Code | 11 | Moved to the latest stable Flutter (3.50.2), upgraded every package (freezed is now stable 4.0.3), added `riverpod_lint`, retook every screenshot and the recording, and shortened the README and this log. |
| Finish | Claude Code | 12 | Added my own "My part" text to the README. |

What confirms the app works: the tests, `flutter analyze` and the runs on a real emulator.

## Prompts

### Plan, in Claude chat

**1.**

> I think the assessment code I am going to make it later. Just tell me in short what it is trying, and wanting, and tell it shortly to me, and which stack should I use.

**2.**

> too easy?

**3.**

> tell me everything i should have.

**4.**

> fvm? and anything such? see my nerdbro what it has that can be added like arb files setup, light dark, dio etc etc

**5.**

> It is using getx, and now I want you to write me the full prompt where you will be telling the Claude Code to open a new repository in the darts folder, and on there make a new Flutter project, and the full task what we have discussed here, and it will find the nerd bro repository on that same folder, and whatever inspiration does it needs, and do everything that the work task PDF is asking for. Go in as deep details as you can and write me the prompt.

### Build, in Claude Code

**6.**

> Read notice_101_prompt.md and do everything in it. and for now use fvm 3.44.0 the current one, dont upgrade it

**7.** The file `notice_101_prompt.md` that prompt 6 points to: the build prompt written in prompt 5. It sets out the stack, architecture, mock API, the optimistic-update rules, tests, docs and the build phases.

<details>
<summary>Full text of <code>notice_101_prompt.md</code></summary>

````markdown
# Build "Notice 101": Flutter assessment for 10 Minute School

You are building my take-home assessment for the Junior Product Engineer (Flutter) role at 10 Minute School. Build the complete app, tests and documentation, working through the phases in section 14. The submission deadline is 16 December 2026.

Work on your own and only stop to ask me if you are truly blocked. When the brief is unclear, choose the simplest sensible reading, continue, and record the choice in the README.

**Priority:** finishing the core well beats starting everything. Every must-have comes before any bonus.

---

## 1. Find the workspace

1. The workspace is my `darts` folder. If the current directory is not it, look for it: `find ~ -maxdepth 5 -type d -iname darts -not -path '*/Library/*' 2>/dev/null`. If there are several matches, ask me which one.
2. If `darts` contains the assessment brief PDF (probably `Assessment Brief.pdf`), read **every page, including the wireframe images**, before you plan. The wireframes decide the layout. If the PDF and this prompt disagree, the PDF wins, except for the decisions in section 4. If the PDF is missing, tell me once and continue from this prompt.
3. Find the NerdBro repository in the same folder. It is probably called `nerdbro-all` or `nerdbro`, with the Flutter app in `frontend/`. If you can't find it, continue without it.
4. Create the new project at `darts/notice_101`. If that folder already exists and is not empty, stop and ask me.

## 2. Using NerdBro as inspiration

NerdBro is the private codebase of KheleShikhi, an app I co-founded. It is **read-only**: do not edit, commit or run anything in it. Do not open `.env` files, database dumps or credentials.

Worth reading, under `frontend/lib/app/`:

| Look at | Learn from it |
|---|---|
| `shared/theme/app_spacing.dart`, `app_radius.dart` | How spacing and radius tokens are named |
| `shared/theme/app_semantic_colors.dart`, `app_color_scheme.dart` | Semantic colours as a `ThemeExtension`, feeding Material's `ColorScheme` |
| `shared/ui/states/` | Skeleton, empty and error widgets, including reduced motion |
| `shared/l10n/localized_formats.dart` | Bangla digits and day-part times such as "বিকাল ৫:৪০" |
| `shared/l10n/error_presentation.dart` | The rule that raw errors never reach the user |
| `frontend/.fvmrc` | FVM setup |

Take the ideas and write new, much smaller code for this app. Do not copy files.

NerdBro uses **GetX and ARB files. This app must not.** The brief requires Riverpod and easy_localization. No GetX, Firebase, Hive, ARB or flavors here.

---

## 3. What the brief asks for

**Goal:** a small notice board on a single screen. Students see notices, and unread ones stand out. Tapping a notice opens it in place and marks it read straight away. A failed save must roll back kindly.

**Mood:** calm, clear, scannable. Unread items are obvious at a glance; read items fade back.

**Palette:** `#0891B2` `#E6F6FA` `#0F2530` `#E5484D`

**Views:** (1) Notices, (2) Notice opened in place, (3) Save failed with rollback.

### Must have
- Fetch notices through a repository from a mock API backed by a local JSON file.
- List with All / Unread filter chips and an unread count badge. Pull to refresh.
- Optimistic mark-as-read when a notice is opened, and Mark all read. Both roll back if the mock save fails. Protected against double taps.
- Tapping a notice expands the card in place to show the full text. There is no detail screen.
- Read state survives an app restart.
- Unread is obvious **without relying on colour alone**.
- A failed save makes the item unread again and shows a snackbar with Retry. Never a raw error.
- The Unread filter has a friendly empty view: "You're all caught up".
- 12 notices in English and Bangla, each with category, time and read flag.
- No random errors. A small debug switch makes the next load or the next save fail once.

### Three states
- **Loading:** skeletons, visible for the whole 5-second mock delay.
- **Empty:** appears when the mock API response is commented out.
- **Error:** message with Retry. Appears when the internet is turned off, and Retry works after reconnecting.

### Bonus (only after every must-have works and is tested)
1. Category filter chips.
2. Swipe to mark read or unread, with undo.
3. An attachment chip when a notice has a link.

### Stack and rules
- Latest stable Flutter, Dart 3.
- `flutter_riverpod` with `riverpod_annotation` codegen, `go_router`, `dio`, `freezed`.
- Folders per feature: `features/<name>/{data,domain,presentation}`. **Screens never import the data layer.**
- Bangla and English with `easy_localization`. No hard-coded user text.
- Colours and spacing come from the theme. Light and dark mode.
- Mock data only. No real API keys.

### Deliverables
- Git repo with at least 3 meaningful commits.
- `flutter analyze` clean, code formatted.
- README: how to run, key decisions, what was cut, what I would do with more time.
- AI usage log: all prompts, in one file, one by one, linked from the README.
- Screenshots of every screen on one phone, plus a 30-second screen recording.

---

## 4. Decisions already made

Record these in the README.

| Unclear in the brief | Decision |
|---|---|
| The mock delay is given as both 5 s and about 0.5 s | GET takes 5 s, so the skeleton can be checked. POST takes 0.5 s. Both are named constants. |
| Asks for 12 notices, supplies 5 | Use the 5 supplied and add the 7 in section 7. |
| "Turn off the internet", but a mock API needs no internet | A Dio interceptor checks connectivity first and fails like a real connection error. |
| `published_at` is a time with no date | Treat it as a time of day. Do not invent dates. Show the latest time first. |
| Swipe-to-unread has no endpoint | Add a mock `POST /notices/{id}/unread`, documented as an extension. |
| Switching filters could refetch | Filter locally from one source of truth, so a chip never costs 5 seconds. The mock API still supports `?filter=unread`, with a test. |

---

## 5. Project setup

```
cd <darts>
fvm flutter create --org com.mzahin --platforms android,ios notice_101
cd notice_101
git init -b main
fvm use stable --pin
```

- If FVM is missing, install it if that is simple. Otherwise use the installed stable Flutter and tell me. Creating the project may need `fvm install stable` first.
- Commit `.fvmrc`; ignore `.fvm/`.
- Add packages with `flutter pub add` so the solver picks compatible current versions. **Check the current docs for the versions you get**, because Riverpod, freezed and the lint packages have had breaking changes.
- Runtime: `flutter_riverpod`, `riverpod_annotation`, `go_router`, `dio`, `freezed_annotation`, `json_annotation`, `easy_localization`, `connectivity_plus`, `shared_preferences`; `url_launcher` only for the attachment bonus.
- Dev: `build_runner`, `riverpod_generator`, `freezed`, `json_serializable`, `flutter_lints`, and `riverpod_lint` if it resolves cleanly. Don't fight version conflicts for a lint package.
- Write a small custom Dio `HttpClientAdapter` for the mock API rather than adding another package.
- Commit generated `*.g.dart` and `*.freezed.dart` files so a fresh clone runs without codegen.
- Set the visible app name to "Notice 101". Remove the counter template and its test.
- Add `.github/workflows/ci.yml`: install the Flutter version from `.fvmrc`, then pub get, format check, analyze, test.

### Known traps
- **Riverpod 3 retries failed providers automatically.** That hides the error state behind repeated loading. Turn it off in `ProviderScope` (`retry: (_, __) => null`) and in test containers.
- **freezed 3** needs `abstract class` or `sealed class` on models.
- **easy_localization** needs `ensureInitialized()` before `runApp`, its assets declared in `pubspec.yaml`, and setup in widget tests.
- **`connectivity_plus`** returns a list of results. It is offline when the list contains `none`.
- **A repeating skeleton animation makes `pumpAndSettle` hang.** Use timed `pump` calls.
- **Bundle fonts; do not fetch them at runtime.** If you add a Bangla font such as Noto Sans Bengali or Hind Siliguri, include its OFL licence. The platform font is an acceptable fallback.

---

## 6. Architecture

```
lib/
  main.dart                        # bootstrap, provider overrides
  app/
    app.dart                       # MaterialApp.router, theme, locale
    router.dart                    # go_router, one route: /
  core/
    theme/                         # colours, spacing, radius, ThemeData, theme mode
    network/                       # Dio setup, connectivity interceptor
    debug/                         # one-shot fault switch
    l10n/                          # locale-aware time and digits
    widgets/                       # skeleton, empty state, error state
  features/notices/
    domain/                        # Notice, NoticeRepository (abstract), NoticeFailure
    data/                          # DTO, mock API adapter, remote source, read-state store, repository impl
    presentation/                  # controller, state, screen, widgets
assets/
  mock/notices.json
  translations/en.json, bn.json
test/
```

This is a guide. Use fewer files where a split adds nothing. It is a one-screen app, and I must be able to explain every file.

**Dependency rule**
- `presentation` → `domain`
- `data` → `domain`
- `domain` → neither

The repository provider is declared against the abstract `NoticeRepository` in `domain`, and overridden with the real implementation in `main.dart`. That wiring is the only place that sees both sides. Add a small test that reads the files under `presentation/` and fails if any of them imports `/data/`.

**Errors:** the data layer converts `DioException` into a sealed `NoticeFailure` (`offline`, `server`, `unexpected`). The presentation layer maps each one to a translation key. Nothing shows `error.toString()`.

---

## 7. Mock API and data

| Call | Returns |
|---|---|
| `GET /notices` | 200 `{ "server_time": "...", "notices": [...] }` |
| `GET /notices?filter=unread` | 200, same shape, only `is_read: false` |
| `POST /notices/{id}/read` | 200 `{ "id": "...", "is_read": true }` |
| `POST /notices/{id}/unread` (extension) | 200 `{ "id": "...", "is_read": false }` |
| `POST /notices/read-all` | 200 `{ "updated": <count> }` |

**Rules**
- Read flags live in memory inside the mock API. After a successful save, the next GET returns the new state.
- After a successful save, also write the flags to `shared_preferences`. At startup the mock API loads the JSON, then applies the saved flags. **A failed save must never be written.**
- Debug failures return a real HTTP 500 through Dio, so the normal error path runs.
- The connectivity interceptor applies to GET and POST, and fails fast when offline rather than after 5 seconds.
- **Empty state:** put one clearly marked line in the mock API, with a comment such as `// EMPTY STATE: comment out the next line`. With it commented out, the code must still compile, analyze cleanly and return an empty list.
- Make delays injectable so tests don't wait.

### The 12 notices

The first five come from the brief. Bangla text copied from that PDF is broken, so **use the text below**.

```json
{
  "notices": [
    { "id": "n_001", "category": "classes", "title_en": "Class rescheduled", "title_bn": "ক্লাসের সময় পরিবর্তন", "body_en": "Tomorrow's Math class moves from 4 PM to 5 PM.", "body_bn": "আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।", "published_at": "09:45:00", "is_read": false },
    { "id": "n_002", "category": "general", "title_en": "Holiday notice", "title_bn": "ছুটির বিজ্ঞপ্তি", "body_en": "Classes will be off on Monday for the national holiday.", "body_bn": "জাতীয় ছুটির কারণে সোমবার ক্লাস বন্ধ থাকবে।", "published_at": "11:59:59", "is_read": true },
    { "id": "n_003", "category": "exams", "title_en": "Exam reminder", "title_bn": "পরীক্ষার অনুস্মারক", "body_en": "Model Test 2 starts tomorrow at 10 AM. Be ready 10 minutes early.", "body_bn": "মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় শুরু হবে। ১০ মিনিট আগে প্রস্তুত থাকুন।", "published_at": "16:00:01", "is_read": false },
    { "id": "n_004", "category": "general", "title_en": "App update available", "title_bn": "অ্যাপের নতুন সংস্করণ এসেছে", "body_en": "Update the app to get the latest fixes and features.", "body_bn": "সর্বশেষ ফিক্স ও ফিচার পেতে অ্যাপ আপডেট করুন।", "published_at": "17:30:00", "is_read": true },
    { "id": "n_005", "category": "classes", "title_en": "Live class recording available", "title_bn": "লাইভ ক্লাসের রেকর্ডিং পাওয়া যাচ্ছে", "body_en": "Yesterday's English class recording is now available.", "body_bn": "গতকালের ইংরেজি ক্লাসের রেকর্ডিং এখন পাওয়া যাচ্ছে।", "published_at": "19:00:00", "is_read": true },
    { "id": "n_006", "category": "exams", "title_en": "Model Test 1 results published", "title_bn": "মডেল টেস্ট ১-এর ফল প্রকাশ", "body_en": "Your Model Test 1 results are ready. Open the result sheet to see your marks in each subject. If you think a mark is wrong, ask for a recheck by Thursday.", "body_bn": "মডেল টেস্ট ১-এর ফল প্রকাশিত হয়েছে। প্রতিটি বিষয়ের নম্বর দেখতে ফলাফল শিট খুলুন। কোনো নম্বর ভুল মনে হলে বৃহস্পতিবারের মধ্যে পুনর্মূল্যায়নের আবেদন করুন।", "published_at": "18:15:00", "is_read": false, "link": "https://example.com/results/model-test-1" },
    { "id": "n_007", "category": "classes", "title_en": "New Physics chapter starts Sunday", "title_bn": "রবিবার থেকে পদার্থবিজ্ঞানের নতুন অধ্যায়", "body_en": "We begin the chapter on Motion this Sunday. Please revise vectors before class.", "body_bn": "এই রবিবার গতি অধ্যায় শুরু হবে। ক্লাসের আগে ভেক্টর অংশটি ঝালিয়ে নিন।", "published_at": "08:30:00", "is_read": false },
    { "id": "n_008", "category": "general", "title_en": "Scheduled maintenance tonight", "title_bn": "আজ রাতে রক্ষণাবেক্ষণ", "body_en": "The app will be unavailable from 2 AM to 4 AM while we make improvements.", "body_bn": "উন্নয়নকাজের জন্য রাত ২টা থেকে ৪টা পর্যন্ত অ্যাপ বন্ধ থাকবে।", "published_at": "20:10:00", "is_read": false },
    { "id": "n_009", "category": "exams", "title_en": "Weekly quiz syllabus", "title_bn": "সাপ্তাহিক কুইজের সিলেবাস", "body_en": "This week's quiz covers Chemistry chapters 3 and 4. It has 25 questions and lasts 20 minutes.", "body_bn": "এ সপ্তাহের কুইজ হবে রসায়নের ৩য় ও ৪র্থ অধ্যায় থেকে। প্রশ্ন ২৫টি, সময় ২০ মিনিট।", "published_at": "14:20:00", "is_read": true, "link": "https://example.com/syllabus/weekly-quiz" },
    { "id": "n_010", "category": "classes", "title_en": "Extra problem-solving class", "title_bn": "অতিরিক্ত সমস্যা সমাধান ক্লাস", "body_en": "Join an extra Higher Math problem-solving class on Friday at 3 PM. Bring the questions you found difficult.", "body_bn": "শুক্রবার বিকাল ৩টায় উচ্চতর গণিতের অতিরিক্ত সমস্যা সমাধান ক্লাসে যোগ দিন। যেসব প্রশ্ন কঠিন লেগেছে, সঙ্গে রাখুন।", "published_at": "12:00:00", "is_read": false },
    { "id": "n_011", "category": "general", "title_en": "Complete your profile", "title_bn": "প্রোফাইল সম্পূর্ণ করুন", "body_en": "Add your class and school so we can show you the right courses.", "body_bn": "সঠিক কোর্স দেখাতে আপনার শ্রেণি ও স্কুলের নাম যোগ করুন।", "published_at": "10:05:00", "is_read": true },
    { "id": "n_012", "category": "general", "title_en": "Share your feedback", "title_bn": "আপনার মতামত জানান", "body_en": "Tell us what is working and what is not. The survey takes two minutes.", "body_bn": "কী ভালো লাগছে আর কী লাগছে না, আমাদের জানান। জরিপে সময় লাগবে দুই মিনিট।", "published_at": "21:00:00", "is_read": true }
  ]
}
```

That is 6 unread and 6 read. `link` is optional. An unknown category must not crash the app; show it as General.

---

## 8. Optimistic updates: the heart of the app

This gets the most care. Simple, correct code matters more than clever code.

### Model

Do not save a copy of the whole list and restore it on failure, because that wipes out other changes made meanwhile. Keep two things:

- **Confirmed notices:** what the server last confirmed.
- **Pending changes:** a map from notice id to the read value the user wants, plus which operation owns it.

What the user sees is *confirmed + pending*. The unread badge is always computed from that and never stored separately.

- **Start a save:** add a pending entry. The UI updates at once.
- **Success:** apply it to confirmed, then remove the pending entry.
- **Failure:** remove only the pending entries **owned by that operation**. The old value shows again by itself.

### Required behaviour

1. **Independent failures.** Open A, then B. A fails, B succeeds. Only A becomes unread.
2. **Mark all read fails.** Only the notices it changed go back to unread. Those already read stay read.
3. **A single save fails after Mark all succeeded.** The notice stays read, because the server has it as read.
4. **Refresh during a save.** Old data arriving mid-save must not undo the optimistic change.
5. **A slow refresh.** A GET that began before a save succeeded can return old flags afterwards. It must not overwrite the newer value. For example, keep a counter per confirmed change and ignore GET flags older than it.
6. **Double tap.** One notice never has two saves in flight. Mark all is disabled while it runs.
7. **Tapping an open card** collapses it and sends nothing.
8. **After a rollback** the card stays open, so the student doesn't lose their place, and looks unread again.
9. **Unread filter.** Opening a notice marks it read, but the open card **stays visible** until it is collapsed or the filter changes. Otherwise it would vanish while being read.
10. **Several failures close together.** Show one snackbar, not a queue. Retry retries everything that failed.
11. **Retry** does nothing for a notice that has since become read.
12. **Offline saves** fail and roll back in the same way.
13. **Undo of a swipe while its save is in flight** waits for that save to finish, then sends the reverse.

Use a `@riverpod` notifier for the controller. Failures reach the UI as one-time events that the screen listens for; the controller never touches `BuildContext`.

---

## 9. Screen and UI

Follow the wireframes. Where they are silent:

**App bar**
- Title, plus an unread badge that counts down at once. Localized digits. Hidden at zero.
- Mark all read, disabled when nothing is unread.
- Overflow menu: language (English / বাংলা), theme (system / light / dark), debug switch. Language and theme are remembered.

**Filters:** All / Unread chips. The category chips (bonus) go in a second, horizontally scrollable row.

**Notice card**
- *Collapsed:* category, title, one or two lines of body, time.
- *Expanded:* full text, plus the attachment chip if there is a link. Animate with `AnimatedSize` or similar, about 200 ms.
- *Unread:* **bold title + a dot + a "New" label**, on a tinted background. Never colour alone.
- *Read:* regular weight and quieter colours, but still comfortably readable.

**States**
- *Loading:* skeleton cards shaped like real cards. Static when reduced motion is on.
- *Refresh:* the existing list stays visible. If a refresh fails, keep the list and show a snackbar with Retry. **The full-screen error is only for when there is nothing to show.**
- *Empty:* friendly icon and text. *Caught up:* a different, happier message.
- *Error:* friendly message and Retry. Offline has its own wording.
- Pull to refresh works in the empty and error states too.

**Debug switch:** a bottom sheet with two toggles, "Fail next load" and "Fail next save". Each works once, then visibly turns itself off. Keep it in release builds too, so reviewers can use it, and mention it in the README.

**Accessibility**
- Screen readers hear title, read or unread, and expanded or collapsed.
- Touch targets at least 48 px.
- No overflow at 1.5x text size, in Bangla, on a 360 px wide phone.
- Text contrast at least 4.5:1. White on `#0891B2` falls short for small text, so check it and use `#0F2530` on `#E6F6FA` where needed.

**Theme:** build light and dark from the four palette colours. No `Color(0x...)` or bare spacing numbers in feature widgets.

---

## 10. Localization

- `assets/translations/en.json` and `bn.json` with identical keys.
- All interface text uses `.tr()`. Notice titles and bodies come from the data, chosen by the current language.
- Times: "5:30 PM" in English; "বিকাল ৫:৩০" in Bangla, with the day-part words in `bn.json`. Suggested: ভোর 4–6, সকাল 6–12, দুপুর 12–15, বিকাল 15–18, সন্ধ্যা 18–20, রাত otherwise.
- Bangla digits in the badge and times.
- Natural, friendly Bangla, not word-for-word translation. Use আপনি throughout.

| Key idea | English | বাংলা |
|---|---|---|
| Caught up | You're all caught up | সব নোটিশ পড়া হয়ে গেছে |
| Save failed | Couldn't save that. The notice is unread again. | সেভ করা যায়নি। নোটিশটি আবার অপঠিত হয়েছে। |
| Retry | Retry | আবার চেষ্টা করুন |
| Offline | You're offline. Check your connection and try again. | ইন্টারনেট সংযোগ নেই। সংযোগ দেখে আবার চেষ্টা করুন। |
| Mark all read | Mark all read | সব পঠিত করুন |

---

## 11. Tests

No test may wait for a real delay. Use a fake repository controlled by `Completer`s.

**Controller:** one test for each behaviour in section 8 that lives in the controller. At the very least 1 to 6, 10 and 11.

**Data**
- The JSON parses into 12 notices. A missing link and an unknown category are handled.
- `?filter=unread` works.
- Read flags survive rebuilding the mock API from storage, and a failed save is not stored.
- A debug failure happens exactly once.

**Formatting:** 11:59:59, 12:00:00 and 16:00:01, in both languages.

**Widgets**
- Skeleton, then list.
- Error, then Retry, then list.
- Opening a notice expands it and drops the badge by one.
- A failed save shows the snackbar, and Retry works.
- The Unread filter shows the caught-up view.

**Guards**
- `presentation/` never imports `data/`.
- `en.json` and `bn.json` have the same keys.

---

## 12. Git

- Commit as you finish each phase, using clear conventional messages (`feat:`, `fix:`, `test:`, `docs:`). Expect 6 to 10 commits.
- Every commit should compile. Use real dates and my existing Git identity.
- **Do not push or create a GitHub repository.** I will do that.

---

## 13. Documentation

### README.md

Short and honest. A reviewer should understand the app in two minutes. In this order:

1. **Notice 101:** one sentence, then screenshots and the recording.
2. **How to run:** with FVM and without. Commands for tests and codegen.
3. **See every state:** exact steps for loading, empty, error, rollback and restart.
4. **Key decisions:** Riverpod structure, the confirmed + pending model and why not a list snapshot, plus section 4.
5. **What I cut.**
6. **With more time.**
7. **How I built this:** use the text below, and correct anything that doesn't match what happened.
8. **My Flutter journey:** use the text below.

```markdown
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
```

Do not claim that I wrote, reviewed or tested something unless I tell you so. Leave the TODO for me.

### AI_PROMPTS.md

Every prompt, in order, word for word, one per heading.

- **Planning, in Claude chat:**
  1. "I think the assessment code I am going to make it later. Just tell me in short what it is trying, and wanting, and tell it shortly to me, and which stack should I use."
  2. "too easy?"
  3. "tell me everything i should have."
  4. "fvm? and anything such? see my nerdbro what it has that can be added like arb files setup, light dark, dio etc etc"
  5. "It is using getx, and now I want you to write me the full prompt where you will be telling the Claude Code to open a new repository in the darts folder, and on there make a new Flutter project, and the full task what we have discussed here, and it will find the nerd bro repository on that same folder, and whatever inspiration does it needs, and do everything that the work task PDF is asking for. Go in as deep details as you can and write me the prompt."
- **Building, in Claude Code:** this whole prompt. If `notice_101_prompt.md` is in `darts`, copy it from there. Then add **every later message I send you** about this project.

### Study guide, outside the repo

Write `darts/notice_101_study_guide.md` **in Bangla**, with code terms in English. Do not commit it. It prepares me to explain this project in an interview:

- What each file does and why it exists, in one or two lines.
- What happens, step by step, from tapping a notice to a successful save, and to a failed one.
- The confirmed + pending model with a small worked example.
- Riverpod for someone who knows GetX and BLoC.
- 15 likely interview questions with short answers.
- 3 small changes to make by hand, to check that I understand the code.

---

## 14. Phases

Keep a task list. After each phase run format, analyze and tests, then commit.

1. **Plan:** read the PDF, wireframes and NerdBro references. Show me a plan of 15 lines or fewer, then carry on without waiting.
2. **Setup:** project, FVM, packages, theme, translations, router, CI.
3. **Data:** models, mock API, connectivity, storage, repository, tests.
4. **List:** screen, cards, filters, badge, all the states, refresh.
5. **Optimistic updates:** controller, rollback, Retry, Mark all, debug switch, tests.
6. **Polish:** dark mode, Bangla, accessibility, small phones.
7. **Bonus:** category chips, then swipe with undo, then attachment chip. Skip any that would destabilise the core, and say so in the README.
8. **Verify:** section 15.
9. **Docs:** README, AI_PROMPTS.md, study guide.

## 15. Verify before you say it is done

Run these and fix whatever fails (prefix with `fvm`):

```
dart run build_runner build --delete-conflicting-outputs
dart format .
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter build apk --debug
```

Also:
- Search `lib/` for hard-coded text, `Color(0x` outside the theme, `package:get/`, and `data/` imports in `presentation/`.
- Comment out the empty-state line, confirm it still analyzes, then restore it.
- Clone the repo into a temporary folder and confirm that `flutter pub get` and `flutter test` work there.

**If a phone, emulator or simulator is available** (`flutter devices`), run the app and use it: skeleton for 5 s, open a notice, badge drops, Mark all, forced save failure, rollback, Retry, forced load failure, offline and reconnect, restart, Bangla, dark mode.

Capture **real** screenshots on that one device into `docs/screenshots/`: list, opened notice, save failed, loading, empty, caught up, error, dark mode, Bangla. Record about 30 seconds with `adb shell screenrecord` or `xcrun simctl io booted recordVideo`. Never fake screenshots. If there is no device, leave a list of what I need to capture.

## 16. Final message to me

In Bangla, short:
- What works, and what you tested on a device versus only in automated tests.
- Anything unfinished or uncertain. Be honest.
- What I still have to do: fill in the README TODO, missing screenshots or video, read the study guide, push to a **public** GitHub repo, and submit the link.

Start with phase 1 now.
````

</details>

### Publish, in Claude Code

**8.** GitHub's "quick setup" page for the new, empty repository, pasted with no other text.

<details>
<summary>Pasted text</summary>

```text
Quick setup — if you’ve done this kind of thing before
or

HTTPS

SSH
https://github.com/mzahin01/notice_101.git
Get started by creating a new file or uploading an existing file. We recommend every repository include a README, LICENSE, and .gitignore.

…or create a new repository on the command line
echo "# notice_101" >> README.md
git init
git add README.md
git commit -m "first commit"
git branch -M main
git remote add origin https://github.com/mzahin01/notice_101.git
git push -u origin main
…or push an existing repository from the command line
git remote add origin https://github.com/mzahin01/notice_101.git
git branch -M main
git push -u origin main
ProTip! Use the URL for this page when adding GitHub as a remote.
```

</details>

### Improve, in Claude Code

**9.** A table of optional improvements, pasted, followed by my question.

<details>
<summary>Pasted table</summary>

```text
আরও ভালো করা যায় (ঐচ্ছিক, লাভের ক্রমে)
কী	লাভ	খরচ
কোডটা নিজে বোঝা, বিশেষ করে notices_controller.dart	ইন্টারভিউতে এটাই সবচেয়ে বড় পার্থক্য গড়বে	২–৩ ঘণ্টা
একটা integration test: খোলা → সেভ ফেল → Retry, emulator-এ	রিভিউয়ার পুরো flow-এর প্রমাণ দেখবে	এক commit
Debug switch-কে Riverpod Notifier বানানো	"পুরোটাই Riverpod-ধাঁচ" বলা যাবে	ছোট
হারানো Retry ঠিক করা: সেভ ফেলের snackbar থাকা অবস্থায় swipe করলে Retry হারিয়ে যায়	ছোট একটা ফাঁক বন্ধ হবে	ছোট
Golden test: light, dark, বাংলা কার্ড	UI ভেঙে গেলে test ধরবে	মাঝারি
Stable freezed: এখন 4.0.0-dev.3	Pre-release নিয়ে প্রশ্ন উঠবে না	সম্ভব না-ও হতে পারে, README-তে কারণ লেখা আছে
```

</details>

> ??? explain them as im new in riverpod im a getx guy

**10.**

> do all. then polish the @README.md and @AI_PROMPTS.md for submitting fully. and then tell me

### Migrate, in Claude Code

**11.**

> migrate this to latest stable Flutter. And do a build and test and if the assignment PDF doesn't require the exact prompts, then just make a summary of the full thing and Don't keep raw chats there. Just write an overall idea what that is and also make the readme.md concise and easy to read. And then by using the latest stable Flutter, which is currently 3.50.2, I guess, do all the screenshots again fully and update the readme and AI prompts accordingly. Based on the assignment requirements.

The brief requires "all prompts in a file one by one", so every prompt stays above, word for word. The summary gives the overall picture, and the long pastes are folded.

### Finish, in Claude Code

**12.**

> - **My part:** I set the requirements and reviewed the plan, ran the app on an
>   emulator to check every state, and read the controller and tests closely enough
>   to explain them.

I pasted my own "My part" text, and Claude Code put it in the README in place of the TODO.
