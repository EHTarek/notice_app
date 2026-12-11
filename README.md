# Notice 101

A calm, single-screen school notice board in Flutter. Students see notices, and unread ones stand out. Tapping a notice opens it in place and marks it read straight away. If the save fails, the change rolls back and a snackbar offers Retry.

English and Bangla · light and dark mode · mock API only (no keys, no network calls).

| Notices | Opened in place | Save failed (rollback) | All caught up |
|---|---|---|---|
| ![](docs/screenshots/02_notices.png) | ![](docs/screenshots/03_notice_opened.png) | ![](docs/screenshots/04_save_failed.png) | ![](docs/screenshots/06_all_caught_up.png) |

| Loading | Empty | Error | Bangla · dark |
|---|---|---|---|
| ![](docs/screenshots/01_loading.png) | ![](docs/screenshots/11_empty.png) | ![](docs/screenshots/10_error.png) | ![](docs/screenshots/09_dark_bangla.png) |

There are more screenshots (Unread filter, swipe with Undo, Bangla light) in [`docs/screenshots/`](docs/screenshots/).

---

## How to run

Requires Flutter 3.47 (stable), Dart 3.13.

```bash
flutter pub get
flutter run                      # any iOS simulator / Android emulator / device
```

The generated code (`*.g.dart`, `*.freezed.dart`) is committed, so `build_runner` is only needed after you change an annotated file:

```bash
dart run build_runner build
```

Checks:

```bash
flutter analyze                  # clean
dart format --set-exit-if-changed lib test integration_test
flutter test                     # 24 unit + widget tests
```

Re-record the demo and screenshots (iOS simulator + ffmpeg):

```bash
tool/record_demo.sh <simulator-udid>   # writes docs/demo.mp4 and docs/screenshots/
```

### Seeing each state (as the brief asks)

| State | How |
|---|---|
| **Loading** | Launch the app. The mock API answers after **5 s**, and the skeleton stays up for that whole time. |
| **Empty** | Comment out the marked line in [`lib/core/mock/mock_notice_server.dart`](lib/core/mock/mock_notice_server.dart) (search for *"Comment out the next line"*). Or open ⋮ → **Debug tools** → *Return no notices on the next load*, then pull to refresh. |
| **Error** | Turn off the internet (airplane mode on a device; turn off the Mac's Wi-Fi for a simulator) and launch the app. Reconnect and tap **Retry**. Or use ⋮ → Debug tools → *Fail the next load*. |
| **Save failed / rollback** | ⋮ → Debug tools → *Fail the next save*, then open an unread notice. |
| **"You're all caught up"** | **Unread** chip → **Mark all read**. |

The debug switches are one-shot: each makes the *next* request fail (or return empty) and then turns itself off. There are no random errors. The Debug tools menu entry only appears in debug builds.

---

## What's in it

**Must-haves**
- Notices are fetched through a repository from a mock API: a Dio `HttpClientAdapter` that serves `assets/mock/notices.json` after 5 s. It covers all four endpoints from the brief, including `GET /notices?filter=unread`.
- All / Unread filter chips, with an unread count badge on the Unread chip, and pull to refresh.
- Tapping a notice expands it in place and marks it read optimistically. The badge counts down in the same frame.
- Mark all read is also optimistic. Both roll back if the save fails, and a snackbar offers Retry. The student never sees a raw error.
- Double taps are guarded: a notice with a save in flight can't send a second one, and Mark all read disables itself while saves are running.
- Read state survives an app restart (`shared_preferences`).
- Skeleton, empty, "all caught up", error + Retry, and refresh-failed snackbar states.
- English + Bangla through easy_localization: all user text, Bangla digits in the badge and times, bilingual notice content. There is no hard-coded user text.
- Colours and spacing come from the theme (`ThemeExtension`s), in light and dark mode, plus a System/Light/Dark switch.

**Bonus (all three)**
- Category filter chips (Exams, Classes, General).
- Swipe either way to mark read/unread, with **Undo**. Swiping never deletes; the card springs back.
- An attachment chip when a notice has a link (opens in the browser), plus a 📎 hint on the collapsed card.

---

## Architecture

```
lib/
  main.dart                    → initializeApp() + runApp
  app/                         composition root: bootstrap, router, DI bindings
  core/
    theme/                     palette (only file with hex values), spacing + semantic colour extensions
    network/                   ApiUrls (every endpoint), Dio provider, connectivity interceptor
    mock/                      MockNoticeServer: the fake backend as a Dio adapter
    debug/                     one-shot failure switches
    l10n/ settings/ storage/   locales + relative time, theme mode, SharedPreferences
    widgets/                   snackbar helper, skeleton, state message view
  features/notices/
    domain/                    Notice entity, filters, failures, NoticesRepository interface
    data/                      DTOs (freezed + json), remote + local datasources, repository impl
    presentation/              controllers (Riverpod), state, screen, widgets
assets/mock/notices.json       12 bilingual notices
assets/translations/{en,bn}.json
```

**Dependency rule:** `presentation → domain ← data`. The `NoticesRepository` interface and its provider live in `domain/`. The data implementation is bound in [`lib/app/app_dependencies.dart`](lib/app/app_dependencies.dart), so presentation code never imports `data/` (a grep for `/data/` under `presentation/` comes back empty). Tests swap the whole backend with a single provider override.

**State:** Riverpod 3 with `riverpod_annotation` codegen, and no `setState`.
- `NoticeBoard` (`AsyncNotifier`) owns the list and every read change.
- `NoticeFilterSelection` and `ExpandedNotice` hold the view state.
- `visibleNotices`, `unreadCount` and `canMarkAllRead` are derived providers.
- `NoticeActions` is a thin UI controller that maps a save outcome to the right snackbar. This keeps `BuildContext` out of the notifier.

---

## Key decisions

1. **The mock API is a Dio `HttpClientAdapter`, not a fake repository.** Requests still go through Dio's real path: interceptors, status codes, JSON decoding and `DioException`s. A 503 from the fake server becomes a `NoticeServerFailure` in exactly the same way a real one would. Moving to a real backend means removing one line in `dio_provider.dart`.
2. **Offline really is offline.** The mock never needs the network, so without help, turning off the internet would change nothing. A `ConnectivityInterceptor` (connectivity_plus) rejects requests with `connectionError` when there's no network, which is the same failure a real HTTP call produces.
3. **In-flight saves are kept in state.** `pendingSaves` (id → target flag) and `markingAllIds` serve three purposes:
   - they are the double-tap guard;
   - they drive the disabled state of Mark all read;
   - they let a pull-to-refresh lay unconfirmed changes over fresh server data, so a just-opened notice can't flicker back to unread.

   A rollback reverts only the notices that call changed.
4. **Mark all read waits for single saves (and vice versa).** This means two rollbacks can never fight over the same notice. The cost is that the button is disabled for about 0.7 s after opening a notice.
5. **Local storage keeps confirmed `{id: isRead}` overrides, never optimistic guesses.** Overrides (rather than a list of read ids) are needed so that swipe-to-unread is remembered too. The mock server forgets everything on restart; local overrides are laid over its response.
6. **Filtering happens on the client.** `?filter=unread` is implemented and tested in the mock and the datasource. The UI still filters one in-memory list, because the badge needs every notice anyway and switching chips shouldn't trigger a 5-second skeleton.
7. **The open notice stays visible under "Unread" until it is closed.** Otherwise, opening it would mark it read and it would vanish while being read.
8. **On rollback the card closes and shows "New" again**, as in the *Save failed* wireframe. A closed card with "New" is the honest picture of "this wasn't saved".
9. **Unread is never shown by colour alone.** There are four cues: a "New" text pill, a bolder title, full vs faded opacity, and screen readers announce "Unread" / "Read" first. Read cards don't fade while they are open.
10. **Riverpod 3's automatic retry is turned off.** Left on, it would silently retry a failed load and hide the error state the brief asks for.
11. **Fixture timestamps are rebased to "now".** The JSON is anchored to a `server_time`, and the mock shifts every `published_at` by `now − server_time`. This keeps "2 h ago", "Yesterday" and "Mon" looking like the wireframe whenever the demo is run. The brief's sample used time-only values (`"09:45:00"`), which can't produce "Yesterday".
12. **Delays.** The brief mentions both 5 s and "about half a second". Loads use 5 s, because the States section asks for the skeleton to be verifiably visible for 5 s. Saves use 0.7 s, since the UI has already changed by then. Both are in `MockServerConfig`.
13. **One filter at a time.** The chips are single-select, matching the single chip row in the wireframe.

## What I cut

- **An offline cache of the list.** If the very first load happens offline you get the error state, even though read flags are stored locally.
- **Automatic retry of failed saves on reconnect.** Retry is manual, through the snackbar.
- **Pagination, push notifications, and a real auth/backend.**
- **Android screenshots.** The app runs on Android (manifest and link queries are configured), but the recording and screenshots are from iOS.
- **Golden tests.** Behaviour is covered by unit and widget tests, and visuals by the scripted walkthrough.

## With more time

- Cache the last list locally (offline-first) and listen to connectivity to refresh automatically on reconnect.
- Add a small outbox for failed saves that replays when the network returns, with the snackbar as a fallback.
- Add golden tests for each state in both themes and both languages, and do a TalkBack/VoiceOver pass with real users.
- Use go_router deep links (`/notices/:id`) so a push notification can open a notice already expanded.
- Have the server return the unread count, so the badge stays right as the list grows past one page.

---

## AI usage

I used an AI coding assistant (Claude Code) to scaffold and write most of the code, tests, scripts and this README from the brief. I then reviewed and verified it by running `flutter analyze`, the test suite, and the scripted walkthrough on a simulator.

**Prompt log:** every prompt, one by one, is in [`docs/AI_PROMPTS.md`](docs/AI_PROMPTS.md).
